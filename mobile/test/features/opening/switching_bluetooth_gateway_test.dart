import 'dart:convert';

import 'package:bluty/features/opening/data/switching_bluetooth_gateway.dart';
import 'package:bluty/features/opening/data/universal_ble_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockReal extends Mock implements UniversalBleGateway;

class _MockOpening extends Mock implements OpeningRepository;

class _MockSecrets extends Mock implements ControllerSecretStore;

class _Simulation implements BluetoothSimulation {
  bool on = false;

  @override
  bool get available => true;

  @override
  Future<bool> enabled() async => on;

  @override
  Stream<bool> watch() => Stream.value(on);

  @override
  Future<void> setEnabled({required bool on}) async => this.on = on;
}

final String _secret = base64Url.encode(List.filled(32, 7)).replaceAll('=', '');

void main() {
  late _MockReal real;
  late _MockOpening opening;
  late _MockSecrets secrets;
  late _Simulation simulation;
  late SwitchingBluetoothGateway gateway;

  setUp(() {
    real = _MockReal();
    opening = _MockOpening();
    secrets = _MockSecrets();
    simulation = _Simulation();
    gateway = SwitchingBluetoothGateway(real, simulation, opening, secrets);
    when(opening.controllers).thenAnswer(
      (_) async => const [
        KnownController(
          id: 'ctl-lobby',
          contractId: 'torres',
          name: 'Lobby principal',
          bleName: 'BLUTY-AAAAAAAAAAAA',
          gateIds: ['g-car', 'g-walk'],
        ),
        KnownController(
          id: 'ctl-social',
          contractId: 'torres',
          name: 'Área social',
          bleName: 'BLUTY-BBBBBBBBBBBB',
          gateIds: ['g-gym'],
        ),
        KnownController(
          id: 'ctl-keyless',
          contractId: 'torres',
          name: null,
          bleName: 'BLUTY-CCCCCCCCCCCC',
          gateIds: ['g-x'],
        ),
      ],
    );
    when(() => secrets.read('ctl-lobby')).thenAnswer((_) async => _secret);
    when(() => secrets.read('ctl-social')).thenAnswer((_) async => _secret);
    when(() => secrets.read('ctl-keyless')).thenAnswer((_) async => null);
  });

  group("off: the phone's Bluetooth", () {
    test('every call goes to it', () async {
      const seen = SeenController(deviceId: 'd', name: 'BLUTY-X', rssi: -50);
      when(real.state).thenAnswer((_) async => RadioState.off);
      when(real.requestPermission).thenAnswer((_) async => false);
      when(real.turnOn).thenAnswer((_) async => false);
      when(real.openSettings).thenAnswer((_) async {});
      when(() => real.scan(timeout: BlutyBle.scanTimeout))
          .thenAnswer((_) => Stream.value(seen));

      expect(await gateway.state(), RadioState.off);
      expect(await gateway.requestPermission(), isFalse);
      expect(await gateway.turnOn(), isFalse);
      await gateway.openSettings();
      expect(await gateway.scan(timeout: BlutyBle.scanTimeout).toList(), [
        seen,
      ]);
      verify(real.openSettings).called(1);
      verifyNever(opening.controllers);
    });
  });

  group('on: the synced controllers, simulated', () {
    setUp(() => simulation.on = true);

    test('Bluetooth ready, without asking the phone', () async {
      expect(await gateway.state(), RadioState.ready);
      expect(await gateway.requestPermission(), isTrue);
      expect(await gateway.turnOn(), isTrue);
      await gateway.openSettings();
      verifyZeroInteractions(real);
    });

    test('found by their Bluetooth names, after a moment, the ones with a key '
        'only', () async {
      final watch = Stopwatch()..start();
      final seen = await gateway.scan(timeout: BlutyBle.scanTimeout).toList();

      expect(
        watch.elapsed,
        greaterThanOrEqualTo(SwitchingBluetoothGateway.searchTime),
      );
      expect(
        [for (final s in seen) s.name],
        ['BLUTY-AAAAAAAAAAAA', 'BLUTY-BBBBBBBBBBBB'],
      );
      expect(seen.first.rssi! > seen.last.rssi!, isTrue);
      verifyZeroInteractions(real);
    });

    test('they answer as ADR-0011 says: open a gate they have, with the '
        "controller's key", () async {
      final seen = await gateway.scan(timeout: BlutyBle.scanTimeout).toList();
      final link = await gateway.connect(
        seen.first.deviceId,
        timeout: BlutyBle.connectTimeout,
      );
      await link.subscribe();
      final answer = link.results.first;
      final nonce = await link.readNonce();
      final command = OpeningCommand(
        gateId: 'g-car',
        membershipId: 'm1',
        deviceIdentifier: 'phone-1',
        direction: OpenDirection.entry,
        occurredAt: DateTime.utc(2026, 10, 20, 12),
        eventId: '00000000-0000-4000-8000-000000000001',
      );
      final sent = encodeCommand(
        command,
        nonce: nonce,
        key: controllerKey(_secret),
      );
      await link.writeCommand(sent);

      expect(
        readResult(
          await answer,
          nonce: nonce,
          key: controllerKey(_secret),
          commandMac: commandMacOf(sent),
        ),
        ControllerStatus.ok,
      );
      await link.disconnect();
      verifyZeroInteractions(real);
    });

    test('each step takes a moment, so the opening screen can be read: '
        'connecting, then verifying', () async {
      final seen = await gateway.scan(timeout: BlutyBle.scanTimeout).toList();

      final connecting = Stopwatch()..start();
      final link = await gateway.connect(
        seen.first.deviceId,
        timeout: BlutyBle.connectTimeout,
      );
      expect(
        connecting.elapsed,
        greaterThanOrEqualTo(SwitchingBluetoothGateway.stepTime),
      );

      await link.subscribe();
      final nonce = await link.readNonce();
      final verifying = Stopwatch()..start();
      await link.writeCommand(
        encodeCommand(
          OpeningCommand(
            gateId: 'g-car',
            membershipId: 'm1',
            deviceIdentifier: 'phone-1',
            direction: OpenDirection.entry,
            occurredAt: DateTime.utc(2026, 10, 20, 12),
            eventId: '00000000-0000-4000-8000-000000000002',
          ),
          nonce: nonce,
          key: controllerKey(_secret),
        ),
      );
      expect(
        verifying.elapsed,
        greaterThanOrEqualTo(SwitchingBluetoothGateway.stepTime),
      );
      // Still well within the app's waits.
      expect(
        SwitchingBluetoothGateway.stepTime,
        lessThan(BlutyBle.answerTimeout),
      );
      await link.disconnect();
    });

    test('a device not simulated: no connection', () async {
      await expectLater(
        gateway.connect('nowhere', timeout: BlutyBle.connectTimeout),
        throwsA(isA<BluetoothFailure>()),
      );
    });
  });
}
