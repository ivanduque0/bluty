import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:flutter_test/flutter_test.dart';

String _secret(int byte) =>
    base64Url.encode(List.filled(32, byte)).replaceAll('=', '');

final _command = OpeningCommand(
  gateId: 'g-car',
  membershipId: 'm1',
  deviceIdentifier: 'phone-1',
  direction: OpenDirection.entry,
  occurredAt: DateTime.utc(2026, 10, 20, 18, 42),
  eventId: '00000000-0000-4000-8000-000000000001',
);

/// A link whose answers the test sends: to check what the app accepts.
class _ScriptedGateway extends FakeBluetoothGateway {
  _ScriptedGateway(this.link);

  final _ScriptedLink link;

  @override
  Future<ControllerLink> connect(
    String deviceId, {
    required Duration timeout,
  }) async => link;
}

class _ScriptedLink implements ControllerLink {
  _ScriptedLink({Uint8List? nonce})
    : nonce = nonce ?? Uint8List.fromList(List.generate(16, (i) => i + 1));

  final Uint8List nonce;
  final answers = StreamController<Uint8List>.broadcast();
  final written = <Uint8List>[];
  bool disconnected = false;

  @override
  Future<void> subscribe() async {}

  @override
  Stream<Uint8List> get results => answers.stream;

  @override
  Future<Uint8List> readNonce() async => nonce;

  @override
  Future<void> writeCommand(Uint8List command) async => written.add(command);

  @override
  Future<void> disconnect() async => disconnected = true;
}

void main() {
  late FakeController lobby;
  late FakeBluetoothGateway bluetooth;
  late List<OpeningStep> steps;

  setUp(() {
    lobby = FakeController(
      deviceId: 'd-lobby',
      bleName: 'BLUTY-AAAAAAAAAAAA',
      secret: _secret(7),
      gateIds: {'g-car'},
    );
    bluetooth = FakeBluetoothGateway(controllers: [lobby]);
    steps = [];
  });

  Future<OpeningOutcome> open({
    String secret = '',
    OpeningCommand? command,
    BluetoothGateway? gateway,
  }) => openGate(
    bluetooth: gateway ?? bluetooth,
    deviceId: 'd-lobby',
    secret: secret.isEmpty ? _secret(7) : secret,
    command: command ?? _command,
    onStep: steps.add,
    answerTimeout: const Duration(milliseconds: 200),
  );

  test('the controller opens the gate and says so, signed: opened', () async {
    expect(await open(), const OpeningOutcome.opened());
    expect(lobby.opened, ['g-car']);
    expect(steps, [OpeningStep.connecting, OpeningStep.verifying]);
  });

  test("out of reach: couldn't connect", () async {
    lobby.reachable = false;

    expect(
      await open(),
      const OpeningOutcome.failed(OpeningFailure.notConnected),
    );
    expect(steps, [OpeningStep.connecting]);
  });

  test('a gate it has not: rejected, with its status', () async {
    expect(
      await open(
        command: OpeningCommand(
          gateId: 'g-other',
          membershipId: 'm1',
          deviceIdentifier: 'phone-1',
          direction: OpenDirection.entry,
          occurredAt: DateTime.utc(2026, 10, 20, 18, 42),
          eventId: '00000000-0000-4000-8000-000000000002',
        ),
      ),
      const OpeningOutcome.failed(
        OpeningFailure.rejected,
        status: ControllerStatus.unknownGate,
      ),
    );
    expect(lobby.opened, isEmpty);
  });

  test("the actuator didn't open: says why, never opened", () async {
    for (final (status, failure) in [
      (
        ControllerStatus.actuatorUnreachable,
        OpeningFailure.actuatorUnreachable,
      ),
      (ControllerStatus.actuatorRejected, OpeningFailure.actuatorRejected),
    ]) {
      lobby.actuator = status;
      expect(await open(), OpeningOutcome.failed(failure, status: status));
    }
    expect(lobby.opened, isEmpty);
  });

  test('waits longer than the controller for its actuator', () {
    // Connecting to a switched-off actuator takes it 2 s per request.
    expect(BlutyBle.answerTimeout, const Duration(seconds: 10));
  });

  test('the answer lost (the gate may have opened): no answer', () async {
    lobby.dropsAnswers = true;

    expect(await open(), const OpeningOutcome.failed(OpeningFailure.noAnswer));
    expect(lobby.opened, ['g-car']);
  });

  test("a key the controller doesn't share: its answer can't be checked, so "
      'no answer (ADR-0011)', () async {
    expect(
      await open(secret: _secret(9)),
      const OpeningOutcome.failed(OpeningFailure.noAnswer),
    );
    expect(lobby.opened, isEmpty);
  });

  group('the answer', () {
    late _ScriptedLink link;
    late Uint8List key;

    setUp(() {
      link = _ScriptedLink();
      key = controllerKey(_secret(7));
    });

    /// Signed for the command the app wrote, unless [commandMac] says
    /// otherwise.
    Uint8List answer(
      ControllerStatus status, {
      Uint8List? nonce,
      Uint8List? commandMac,
    }) => signResult(
      status.code,
      nonce: nonce ?? link.nonce,
      key: key,
      commandMac: commandMac ?? commandMacOf(link.written.single),
    );

    test(
      'a forged one is ignored; the signed one that follows counts',
      () async {
        final outcome = open(gateway: _ScriptedGateway(link));
        await pumpEventQueue();
        link.answers
          ..add(Uint8List.fromList(List.filled(17, 0)))
          ..add(answer(ControllerStatus.ok));

        expect(await outcome, const OpeningOutcome.opened());
        expect(link.written, hasLength(1));
        expect(link.disconnected, isTrue);
      },
    );

    test('one signed for another nonce (a replay) is ignored', () async {
      final outcome = open(gateway: _ScriptedGateway(link));
      await pumpEventQueue();
      link.answers.add(
        answer(ControllerStatus.ok, nonce: Uint8List(16)..fillRange(0, 16, 5)),
      );

      expect(
        await outcome,
        const OpeningOutcome.failed(OpeningFailure.noAnswer),
      );
      expect(link.disconnected, isTrue);
    });

    test(
      'a recorded answer to another command, with the same nonce served '
      "again (a fake controller): no answer, so it can't fake an opening",
      () async {
        final outcome = open(gateway: _ScriptedGateway(link));
        await pumpEventQueue();
        link.answers.add(
          answer(
            ControllerStatus.ok,
            commandMac: Uint8List(32)..fillRange(0, 32, 3),
          ),
        );

        expect(
          await outcome,
          const OpeningOutcome.failed(OpeningFailure.noAnswer),
        );
      },
    );

    for (final (name, nonce) in [
      ('all zeros', Uint8List(16)),
      ('too short', Uint8List.fromList(List.filled(8, 1))),
    ]) {
      test("a nonce $name: couldn't connect, nothing written", () async {
        final odd = _ScriptedLink(nonce: nonce);

        expect(
          await open(gateway: _ScriptedGateway(odd)),
          const OpeningOutcome.failed(OpeningFailure.notConnected),
        );
        expect(odd.written, isEmpty);
        expect(odd.disconnected, isTrue);
      });
    }

    test('the wait for the answer starts once the command is written '
        '(a slow long write)', () async {
      final slow = _SlowWriteLink(key);

      expect(
        await open(gateway: _ScriptedGateway(slow)),
        const OpeningOutcome.opened(),
      );
    });

    test('the controller hangs up without answering: no answer', () async {
      final outcome = open(gateway: _ScriptedGateway(link));
      await pumpEventQueue();
      await link.answers.close();

      expect(
        await outcome,
        const OpeningOutcome.failed(OpeningFailure.noAnswer),
      );
      expect(link.disconnected, isTrue);
    });

    test("the write fails: couldn't connect, nothing left waiting", () async {
      final failing = _FailingWriteLink();
      final outcome = await open(gateway: _ScriptedGateway(failing));
      await failing.answers.close();
      await pumpEventQueue();

      expect(outcome, const OpeningOutcome.failed(OpeningFailure.notConnected));
      expect(failing.disconnected, isTrue);
    });

    test('heard even when it comes before the write completes', () async {
      final early = _EarlyLink(key);
      expect(
        await open(gateway: _ScriptedGateway(early)),
        const OpeningOutcome.opened(),
      );
    });
  });

  test('always disconnects, whatever happens', () async {
    final link = _ScriptedLink();
    await open(gateway: _ScriptedGateway(link));

    expect(link.disconnected, isTrue);
  });
}

/// Answers inside `writeCommand`, before it returns: the app must already be
/// listening (the result stream doesn't buffer).
class _EarlyLink extends _ScriptedLink {
  _EarlyLink(this.key);

  final Uint8List key;

  @override
  Future<void> writeCommand(Uint8List command) async {
    answers.add(
      signResult(
        ControllerStatus.ok.code,
        nonce: nonce,
        key: key,
        commandMac: commandMacOf(command),
      ),
    );
    await super.writeCommand(command);
  }
}

/// Takes longer to write than the app waits for an answer, then answers.
class _SlowWriteLink extends _ScriptedLink {
  _SlowWriteLink(this.key);

  final Uint8List key;

  @override
  Future<void> writeCommand(Uint8List command) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await super.writeCommand(command);
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 50)).then(
        (_) => answers.add(
          signResult(
            ControllerStatus.ok.code,
            nonce: nonce,
            key: key,
            commandMac: commandMacOf(command),
          ),
        ),
      ),
    );
  }
}

class _FailingWriteLink extends _ScriptedLink {
  @override
  Future<void> writeCommand(Uint8List command) async =>
      throw const BluetoothFailure('write');
}
