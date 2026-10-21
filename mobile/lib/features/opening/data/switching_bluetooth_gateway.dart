import 'dart:typed_data';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/data/universal_ble_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:injectable/injectable.dart';

/// The app's [BluetoothGateway]: the phone's Bluetooth, or — in dev, with
/// the switch in "Abrir" on — the person's synced controllers simulated
/// ([FakeController], with their real key), so the whole opening flow runs
/// without a controller.
@LazySingleton(as: BluetoothGateway, env: [Env.app])
class SwitchingBluetoothGateway implements BluetoothGateway {
  SwitchingBluetoothGateway(
    this._real,
    this._simulation,
    this._opening,
    this._secrets,
  );

  final UniversalBleGateway _real;
  final BluetoothSimulation _simulation;
  final OpeningRepository _opening;
  final ControllerSecretStore _secrets;

  /// How long a simulated search takes before the controllers show up.
  static const searchTime = Duration(milliseconds: 1200);

  /// How long each simulated step takes (connecting, verifying): enough to
  /// read frame 11's steps, well within the app's waits.
  static const stepTime = Duration(milliseconds: 1500);

  /// The controllers of the last simulated search: the link must reach the
  /// same one (its nonce lives there).
  FakeBluetoothGateway? _simulated;

  @override
  Future<RadioState> state() async =>
      await _simulation.enabled() ? RadioState.ready : await _real.state();

  @override
  Future<bool> requestPermission() async =>
      await _simulation.enabled() || await _real.requestPermission();

  @override
  Future<bool> turnOn() async =>
      await _simulation.enabled() || await _real.turnOn();

  @override
  Future<void> openSettings() async {
    if (!await _simulation.enabled()) await _real.openSettings();
  }

  @override
  Stream<SeenController> scan({required Duration timeout}) async* {
    if (!await _simulation.enabled()) {
      yield* _real.scan(timeout: timeout);
      return;
    }
    final simulated = _simulated = await _controllers();
    await Future<void>.delayed(searchTime);
    yield* simulated.scan(timeout: timeout);
  }

  @override
  Future<ControllerLink> connect(
    String deviceId, {
    required Duration timeout,
  }) async {
    if (!await _simulation.enabled()) {
      return await _real.connect(deviceId, timeout: timeout);
    }
    final simulated = _simulated ??= await _controllers();
    await Future<void>.delayed(stepTime);
    return _PacedLink(await simulated.connect(deviceId, timeout: timeout));
  }

  /// One per synced controller with a key, nearest first.
  Future<FakeBluetoothGateway> _controllers() async {
    final controllers = <FakeController>[];
    for (final known in await _opening.controllers()) {
      final secret = await _secrets.read(known.id);
      if (secret == null) continue;
      controllers.add(
        FakeController(
          deviceId: 'simulated-${known.id}',
          bleName: known.bleName,
          secret: secret,
          gateIds: known.gateIds.toSet(),
          rssi: -55 - 10 * controllers.length,
        ),
      );
    }
    return FakeBluetoothGateway(controllers: controllers);
  }
}

/// A simulated controller that takes [SwitchingBluetoothGateway.stepTime] to
/// handle the command, as the verifying step's moment on screen.
class _PacedLink implements ControllerLink {
  _PacedLink(this._link);

  final ControllerLink _link;

  @override
  Future<void> subscribe() => _link.subscribe();

  @override
  Stream<Uint8List> get results => _link.results;

  @override
  Future<Uint8List> readNonce() => _link.readNonce();

  @override
  Future<void> writeCommand(Uint8List command) async {
    await Future<void>.delayed(SwitchingBluetoothGateway.stepTime);
    await _link.writeCommand(command);
  }

  @override
  Future<void> disconnect() => _link.disconnect();
}
