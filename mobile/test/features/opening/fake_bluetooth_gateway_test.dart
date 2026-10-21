import 'dart:convert';
import 'dart:typed_data';

import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

const _secret = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8';

void main() {
  late DateTime now;
  late FakeController lobby;
  late FakeBluetoothGateway gateway;
  final key = controllerKey(_secret);

  setUp(() {
    now = DateTime.utc(2026, 10, 20, 12);
    lobby = FakeController(
      deviceId: 'dev-lobby',
      bleName: 'BLUTY-3F2A9C1D4E5B',
      secret: _secret,
      gateIds: {'g1', 'g2'},
      rssi: -55,
      clock: () => now,
    );
    gateway = FakeBluetoothGateway(controllers: [lobby]);
  });

  OpeningCommand command({String gateId = 'g1'}) => OpeningCommand(
    gateId: gateId,
    membershipId: 'm1',
    deviceIdentifier: '9774d56d682e549c',
    direction: OpenDirection.entry,
    occurredAt: now,
    eventId: 'e1',
  );

  /// Subscribes, reads a nonce, writes [build]'s command; the status read
  /// back with [answerKey], or null if no valid answer.
  Future<ControllerStatus?> exchange(
    Uint8List Function(Uint8List nonce) build, {
    Uint8List? answerKey,
    void Function()? beforeWrite,
  }) async {
    final link = await gateway.connect(
      'dev-lobby',
      timeout: BlutyBle.connectTimeout,
    );
    await link.subscribe();
    final answer = link.results.first;
    final nonce = await link.readNonce();
    beforeWrite?.call();
    final sent = build(nonce);
    await link.writeCommand(sent);
    final result = await answer.timeout(
      const Duration(milliseconds: 200),
      onTimeout: () => Uint8List(0),
    );
    await link.disconnect();
    return readResult(
      result,
      nonce: nonce,
      key: answerKey ?? key,
      // As the controller binds it: zeros for a command too short for a MAC.
      commandMac: sent.length >= BlutyBle.macLength
          ? commandMacOf(sent)
          : Uint8List(BlutyBle.macLength),
    );
  }

  test('scanning finds the controllers advertising the service', () async {
    final seen = await gateway.scan(timeout: BlutyBle.scanTimeout).toList();

    expect(seen, const [
      SeenController(
        deviceId: 'dev-lobby',
        name: 'BLUTY-3F2A9C1D4E5B',
        rssi: -55,
      ),
    ]);
  });

  test('a good command opens its gate, and the answer is signed', () async {
    final status = await exchange(
      (nonce) => encodeCommand(command(), nonce: nonce, key: key),
    );

    expect(status, ControllerStatus.ok);
    expect(lobby.opened, ['g1']);
  });

  test('the wrong key: bad_hmac, which the app cannot verify either', () async {
    final otherKey = Uint8List(32);
    final status = await exchange(
      (nonce) => encodeCommand(command(), nonce: nonce, key: otherKey),
      answerKey: otherKey,
    );

    expect(status, isNull);
    expect(lobby.opened, isEmpty);
  });

  test('a nonce older than 10 seconds has expired', () async {
    final status = await exchange(
      (nonce) => encodeCommand(command(), nonce: nonce, key: key),
      beforeWrite: () => now = now.add(const Duration(seconds: 11)),
    );

    expect(status, ControllerStatus.nonceExpired);
    expect(lobby.opened, isEmpty);
  });

  test('a nonce is good once', () async {
    final link = await gateway.connect('dev-lobby', timeout: Duration.zero);
    await link.subscribe();
    final answers = <Uint8List>[];
    final subscription = link.results.listen(answers.add);
    final nonce = await link.readNonce();
    final bytes = encodeCommand(command(), nonce: nonce, key: key);

    await link.writeCommand(bytes);
    await link.writeCommand(bytes);
    await Future<void>.delayed(Duration.zero);

    expect(
      [
        for (final a in answers)
          readResult(
            a,
            nonce: nonce,
            key: key,
            commandMac: commandMacOf(bytes),
          ),
      ],
      [ControllerStatus.ok, null],
      reason: 'the second answer is signed with a zero nonce: no nonce left',
    );
    expect(lobby.opened, ['g1']);
    await subscription.cancel();
  });

  test("a gate that isn't this controller's", () async {
    expect(
      await exchange(
        (nonce) => encodeCommand(
          command(gateId: 'elsewhere'),
          nonce: nonce,
          key: key,
        ),
      ),
      ControllerStatus.unknownGate,
    );
    expect(lobby.opened, isEmpty);
  });

  test('a short or unknown-version command is a bad request', () async {
    expect(
      await exchange((_) => Uint8List.fromList([0x01, 0x7b, 0x7d])),
      ControllerStatus.badRequest,
    );
    expect(
      await exchange((nonce) {
        final bytes = encodeCommand(command(), nonce: nonce, key: key);
        return bytes..[0] = 0x02;
      }),
      ControllerStatus.badRequest,
    );
  });

  test('a signed body that is not JSON is a bad request', () async {
    final status = await exchange(
      (nonce) => signCommandBody(
        Uint8List.fromList(utf8.encode('not json')),
        nonce: nonce,
        key: key,
      ),
    );

    expect(status, ControllerStatus.badRequest);
  });

  test(
    'an answer lost on the way never arrives, but the gate opened',
    () async {
      lobby.dropsAnswers = true;

      expect(
        await exchange(
          (nonce) => encodeCommand(command(), nonce: nonce, key: key),
        ),
        isNull,
      );
      expect(lobby.opened, ['g1']);
    },
  );

  test('one that is out of reach does not connect', () async {
    lobby.reachable = false;

    expect(
      () => gateway.connect('dev-lobby', timeout: BlutyBle.connectTimeout),
      throwsA(isA<BluetoothFailure>()),
    );
  });

  test('the radio state and the permission are as set', () async {
    gateway
      ..radioState = RadioState.denied
      ..grantsPermission = true;

    expect(await gateway.state(), RadioState.denied);
    expect(await gateway.requestPermission(), isTrue);
    expect(await gateway.state(), RadioState.ready);
  });
}
