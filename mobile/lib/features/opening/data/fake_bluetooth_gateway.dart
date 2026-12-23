import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';

/// A [BluetoothGateway] with controllers played in memory, each following
/// ADR-0011 as the firmware must: for tests and integration tests (ADR-0010),
/// without a phone's Bluetooth or an ESP32.
@LazySingleton(as: BluetoothGateway, env: [Env.test])
class FakeBluetoothGateway implements BluetoothGateway {
  FakeBluetoothGateway({List<FakeController> controllers = const []})
    : controllers = [...controllers];

  @factoryMethod
  factory FakeBluetoothGateway.empty() => FakeBluetoothGateway();

  final List<FakeController> controllers;
  RadioState radioState = RadioState.ready;

  /// Whether asking for the permission grants it.
  bool grantsPermission = true;

  /// Whether the system turns Bluetooth on when asked (Android).
  bool turnsOn = true;
  int settingsOpened = 0;

  @override
  Future<RadioState> state() async => radioState;

  @override
  Future<bool> requestPermission() async {
    if (grantsPermission && radioState == RadioState.denied) {
      radioState = RadioState.ready;
    }
    return grantsPermission;
  }

  @override
  Future<bool> turnOn() async {
    if (turnsOn && radioState == RadioState.off) radioState = RadioState.ready;
    return turnsOn;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Stream<SeenController> scan({required Duration timeout}) =>
      Stream.fromIterable([
        for (final controller in controllers)
          if (controller.reachable)
            SeenController(
              deviceId: controller.deviceId,
              name: controller.bleName,
              rssi: controller.rssi,
            ),
      ]);

  @override
  Future<ControllerLink> connect(
    String deviceId, {
    required Duration timeout,
  }) async {
    final controller = controllers
        .where((c) => c.deviceId == deviceId && c.reachable)
        .firstOrNull;
    if (controller == null) throw const BluetoothFailure('connect');
    return _FakeLink(controller);
  }
}

/// A controller as ADR-0011 defines it: hands out a nonce per connection
/// (10 s, once), checks the command (length and version, nonce, HMAC, gate)
/// and answers signed, once its [actuator] has; with `ok`, records the gate as
/// [opened].
class FakeController {
  FakeController({
    required this.deviceId,
    required this.bleName,
    required String secret,
    required this.gateIds,
    this.rssi = -60,
    DateTime Function()? clock,
    Random? random,
  }) : _key = controllerKey(secret),
       _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  final String deviceId;
  final String bleName;
  final Set<String> gateIds;
  final int rssi;
  final Uint8List _key;
  final DateTime Function() _clock;
  final Random _random;

  /// Out of reach: not seen, doesn't connect.
  bool reachable = true;

  /// Handles the command (and opens) but its answer never reaches the phone,
  /// as when the notification is lost: the app times out, the gate opened.
  bool dropsAnswers = false;

  /// What its actuator does with an accepted command: `ok` opens.
  ControllerStatus actuator = ControllerStatus.ok;

  /// The gates it opened, in order.
  final List<String> opened = [];

  Uint8List? _nonce;
  DateTime? _nonceAt;

  Uint8List _readNonce() {
    _nonce = Uint8List.fromList(
      List.generate(BlutyBle.nonceLength, (_) => _random.nextInt(256)),
    );
    _nonceAt = _clock();
    return _nonce!;
  }

  /// The signed answer, or null when it [dropsAnswers]. Forgets the nonce
  /// whatever the answer.
  Uint8List? _receive(Uint8List command) {
    final nonce = _nonce;
    final checked = _check(command, nonce);
    final status = checked == ControllerStatus.ok ? actuator : checked;
    _nonce = null;
    _nonceAt = null;
    if (status == ControllerStatus.ok) {
      opened.add(_gateId(command)!);
    }
    if (dropsAnswers) return null;
    return signResult(
      status.code,
      nonce: nonce ?? Uint8List(BlutyBle.nonceLength),
      key: _key,
      // Bound to the command as received; one too short to have a MAC gets
      // zeros (ADR-0011).
      commandMac: command.length >= BlutyBle.macLength
          ? commandMacOf(command)
          : Uint8List(BlutyBle.macLength),
    );
  }

  ControllerStatus _check(Uint8List command, Uint8List? nonce) {
    if (command.length < 1 + 2 + BlutyBle.macLength ||
        command.first != BlutyBle.version) {
      return ControllerStatus.badRequest;
    }
    final at = _nonceAt;
    if (nonce == null ||
        at == null ||
        _clock().difference(at) >= BlutyBle.nonceLifetime) {
      return ControllerStatus.nonceExpired;
    }
    final signed = command.sublist(0, command.length - BlutyBle.macLength);
    final mac = command.sublist(command.length - BlutyBle.macLength);
    final expected = Hmac(sha256, _key).convert([...nonce, ...signed]).bytes;
    if (!constantTimeEquals(mac, expected)) return ControllerStatus.badHmac;
    final gateId = _gateId(command);
    if (gateId == null) return ControllerStatus.badRequest;
    if (!gateIds.contains(gateId)) return ControllerStatus.unknownGate;
    return ControllerStatus.ok;
  }

  /// The body's `gateId`; null if the body isn't a JSON object with one.
  String? _gateId(Uint8List command) {
    try {
      final body = jsonDecode(
        utf8.decode(command.sublist(1, command.length - BlutyBle.macLength)),
      );
      return body is Map<String, Object?> && body['gateId'] is String
          ? body['gateId']! as String
          : null;
    } on FormatException {
      return null;
    }
  }
}

class _FakeLink implements ControllerLink {
  _FakeLink(this._controller);

  final FakeController _controller;
  final _results = StreamController<Uint8List>.broadcast();
  bool _subscribed = false;

  @override
  Stream<Uint8List> get results => _results.stream;

  @override
  Future<void> subscribe() async => _subscribed = true;

  @override
  Future<Uint8List> readNonce() async {
    if (!_controller.reachable) throw const BluetoothFailure('read nonce');
    return _controller._readNonce();
  }

  @override
  Future<void> writeCommand(Uint8List command) async {
    if (!_controller.reachable) throw const BluetoothFailure('write');
    final answer = _controller._receive(command);
    // Notified after the write completes, as a real controller would.
    if (answer != null && _subscribed) {
      scheduleMicrotask(() => _results.add(answer));
    }
  }

  @override
  Future<void> disconnect() async {
    _controller
      .._nonce = null
      .._nonceAt = null;
    await _results.close();
  }
}
