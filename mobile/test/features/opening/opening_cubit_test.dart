import 'dart:convert';

import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/opening/presentation/opening_cubit.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockOpening extends Mock implements OpeningRepository;

class _MockSync extends Mock implements SyncRepository;

class _MockBiometrics extends Mock implements BiometricRepository;

class _MockDevice extends Mock implements DeviceIdentity;

final String _secret = base64Url.encode(List.filled(32, 7)).replaceAll('=', '');

OpeningMembership _membership({bool suspended = false}) => OpeningMembership(
  id: 'm1',
  contractId: 'torres',
  contractName: 'Torres del Parque',
  unitId: 'un-1',
  unitLabel: 'Apto 301',
  role: MemberRole.primary,
  suspended: suspended,
  scheduleMode: ScheduleMode.always,
  schedule: const [],
  timeZone: 'America/Bogota',
  gates: const {'g-car': GateAccess(name: 'Portón vehicular', allowed: true)},
  services: const {OpeningService.bluetooth: ServiceAccess(allowed: true)},
);

const OpeningRequest _request = OpeningRequest(
  controllerId: 'ctl-lobby',
  deviceId: 'd-lobby',
  controllerName: 'Lobby principal',
  contractName: 'Torres del Parque',
  gateId: 'g-car',
  gateName: 'Portón vehicular',
  membershipId: 'm1',
  direction: OpenDirection.entry,
);

void main() {
  late FakeController lobby;
  late FakeBluetoothGateway bluetooth;
  late _MockOpening opening;
  late _MockSync sync;
  late _MockBiometrics biometrics;
  late _MockDevice device;

  setUpAll(loadTimeZones);

  setUp(() {
    lobby = FakeController(
      deviceId: 'd-lobby',
      bleName: 'BLUTY-AAAAAAAAAAAA',
      secret: _secret,
      gateIds: {'g-car'},
    );
    bluetooth = FakeBluetoothGateway(controllers: [lobby]);
    opening = _MockOpening();
    sync = _MockSync();
    biometrics = _MockBiometrics();
    device = _MockDevice();
    when(opening.memberships).thenAnswer((_) async => [_membership()]);
    when(() => opening.controllerSecret('ctl-lobby'))
        .thenAnswer((_) async => _secret);
    when(sync.validity).thenAnswer(
      (_) async => SyncValidity(
        syncedAt: DateTime.now().subtract(const Duration(hours: 1)),
        validityDays: 7,
      ),
    );
    when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(false));
    when(() => device.identifier).thenAnswer((_) async => 'phone-1');
  });

  OpeningCubit cubit() =>
      OpeningCubit(bluetooth, opening, sync, biometrics, device);

  Future<List<OpeningState>> run(OpeningCubit cubit) async {
    final states = <OpeningState>[];
    final watching = cubit.stream.listen(states.add);
    await cubit.start(_request, biometricReason: 'Confirma que eres tú');
    // States reach the stream asynchronously.
    await pumpEventQueue();
    await watching.cancel();
    await cubit.close();
    return states;
  }

  test('may open: connects, verifies and opens (frames 11 → 12)', () async {
    final before = DateTime.now();
    final states = await run(cubit());

    // Checking first: the access again, the fingerprint / Face ID.
    expect(states.first, const OpeningState.checking());
    expect(states.sublist(1, 3), const [
      OpeningState.connecting(OpeningStep.connecting),
      OpeningState.connecting(OpeningStep.verifying),
    ]);
    final opened = states.last as OpeningOpened;
    expect(opened.at.isBefore(before), isFalse);
    expect(lobby.opened, ['g-car']);
  });

  test('the command carries this phone, the membership, the direction and a '
      'new event each time', () async {
    final first = cubit();
    await run(first);
    final second = cubit();
    await run(second);

    expect(first.lastCommand!.deviceIdentifier, 'phone-1');
    expect(first.lastCommand!.membershipId, 'm1');
    expect(first.lastCommand!.direction, OpenDirection.entry);
    expect(first.lastCommand!.eventId, matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(second.lastCommand!.eventId, isNot(first.lastCommand!.eventId));
  });

  test('denied by now (it changed since the list): the reason, without '
      'connecting (frame 21)', () async {
    when(opening.memberships)
        .thenAnswer((_) async => [_membership(suspended: true)]);

    final states = await run(cubit());

    expect(
      states.last,
      OpeningState.denied(
        const AccessDenied(DenialReason.membershipSuspended),
        _membership(suspended: true),
      ),
    );
    expect(lobby.opened, isEmpty);
  });

  test('the membership gone since: denied, without connecting', () async {
    when(opening.memberships).thenAnswer((_) async => []);

    final states = await run(cubit());

    expect(states.last, isA<OpeningDenied>());
    expect(lobby.opened, isEmpty);
  });

  group('fingerprint / Face ID', () {
    setUp(() {
      when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(true));
    });

    test('on and confirmed: opens', () async {
      when(() => biometrics.confirm('Confirma que eres tú'))
          .thenAnswer((_) async => true);

      expect((await run(cubit())).last, isA<OpeningOpened>());
    });

    test('on and not confirmed: back, without connecting', () async {
      when(() => biometrics.confirm(any())).thenAnswer((_) async => false);

      expect((await run(cubit())).last, const OpeningState.cancelled());
      expect(lobby.opened, isEmpty);
    });
  });

  test("out of reach: couldn't connect (failed)", () async {
    lobby.reachable = false;

    expect(
      (await run(cubit())).last,
      const OpeningState.failed(OpeningFailure.notConnected),
    );
  });

  test('no key for the controller (needs a sync): rejected, without '
      'connecting', () async {
    when(() => opening.controllerSecret('ctl-lobby'))
        .thenAnswer((_) async => null);

    expect(
      (await run(cubit())).last,
      const OpeningState.failed(OpeningFailure.rejected),
    );
    expect(lobby.opened, isEmpty);
  });

  for (final (name, secret) in [
    ('not base64', 'not a key!!'),
    ('the wrong size', 'AAAA'),
  ]) {
    test('a key $name (a bad sync): rejected, without connecting or getting '
        'stuck', () async {
      when(() => opening.controllerSecret('ctl-lobby'))
          .thenAnswer((_) async => secret);

      expect(
        (await run(cubit())).last,
        const OpeningState.failed(OpeningFailure.rejected),
      );
      expect(lobby.opened, isEmpty);
    });
  }

  group('a locked gate touched, to see why', () {
    final explain = _request.copyWith(explainOnly: true);

    test('still denied: the reason', () async {
      when(opening.memberships)
          .thenAnswer((_) async => [_membership(suspended: true)]);
      final why = cubit();

      await why.start(explain, biometricReason: 'r');

      expect(why.state, isA<OpeningDenied>());
      await why.close();
    });

    test(
      'allowed by now: back to the list, never opening it unasked',
      () async {
        final why = cubit();

        await why.start(explain, biometricReason: 'r');

        expect(why.state, const OpeningState.cancelled());
        expect(lobby.opened, isEmpty);
        verifyNever(biometrics.watchEnabled);
        await why.close();
      },
    );
  });

  test('"Reintentar" tries again', () async {
    lobby.reachable = false;
    final retrying = cubit();
    await retrying.start(_request, biometricReason: 'r');
    expect(retrying.state, isA<OpeningUnsuccessful>());

    lobby.reachable = true;
    await retrying.retry();

    expect(retrying.state, isA<OpeningOpened>());
    await retrying.close();
  });
}
