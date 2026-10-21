import 'dart:async';

import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/opening/presentation/scan_cubit.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockOpening extends Mock implements OpeningRepository;

class _MockSync extends Mock implements SyncRepository;

/// Sightings arrive when the test sends them; the scan ends when it closes.
class _LiveGateway extends FakeBluetoothGateway {
  StreamController<SeenController> sightings = StreamController();
  final all = <StreamController<SeenController>>[];
  Duration? timeout;
  int scans = 0;

  @override
  Stream<SeenController> scan({required Duration timeout}) {
    this.timeout = timeout;
    scans++;
    sightings = StreamController();
    all.add(sightings);
    return sightings.stream;
  }
}

const _membership = OpeningMembership(
  id: 'm1',
  contractId: 'torres',
  contractName: 'Torres del Parque',
  unitId: 'un-1',
  unitLabel: 'Apto 1',
  role: MemberRole.primary,
  suspended: false,
  scheduleMode: ScheduleMode.always,
  schedule: [],
  timeZone: 'America/Bogota',
  gates: {'g-car': GateAccess(name: 'Portón vehicular', allowed: true)},
  services: {OpeningService.bluetooth: ServiceAccess(allowed: true)},
);

const _lobby = KnownController(
  id: 'ctl-lobby',
  contractId: 'torres',
  name: 'Lobby principal',
  bleName: 'BLUTY-AAAAAAAAAAAA',
  gateIds: ['g-car'],
);

const _seenLobby = SeenController(
  deviceId: 'd-lobby',
  name: 'BLUTY-AAAAAAAAAAAA',
  rssi: -50,
);

void main() {
  late _LiveGateway bluetooth;
  late _MockOpening opening;
  late _MockSync sync;

  setUpAll(loadTimeZones);

  setUp(() {
    bluetooth = _LiveGateway();
    opening = _MockOpening();
    sync = _MockSync();
    when(opening.memberships).thenAnswer((_) async => [_membership]);
    when(opening.controllers).thenAnswer((_) async => [_lobby]);
    when(sync.validity).thenAnswer(
      (_) async => SyncValidity(
        syncedAt: DateTime.now().subtract(const Duration(hours: 1)),
        validityDays: 7,
      ),
    );
  });

  ScanCubit cubit() => ScanCubit(bluetooth, opening, sync);

  test('searching first, for 8 seconds (frame 07)', () async {
    final scan = cubit();
    final started = scan.start();
    await pumpEventQueue();

    expect(scan.state, const ScanState());
    expect(bluetooth.timeout, BlutyBle.scanTimeout);

    await bluetooth.sightings.close();
    await started;
    await scan.close();
  });

  test('a controller of the contracts seen: found, with its gates, and still '
      'listening until the scan ends (frame 08)', () async {
    final scan = cubit();
    final started = scan.start();
    await pumpEventQueue();

    bluetooth.sightings.add(_seenLobby);
    await pumpEventQueue();

    expect(scan.state.phase, ScanPhase.found);
    expect(scan.state.nearby.single.controllerId, 'ctl-lobby');
    expect(scan.state.nearby.single.signal, Signal.strong);

    bluetooth.sightings.add(_seenLobby.copyWith(rssi: -80));
    await pumpEventQueue();
    expect(scan.state.nearby.single.signal, Signal.weak);

    await bluetooth.sightings.close();
    await started;
    expect(scan.state.phase, ScanPhase.found);
    await scan.close();
  });

  test('only strangers seen: still searching, then none (frame 09)', () async {
    final scan = cubit();
    final started = scan.start();
    await pumpEventQueue();

    bluetooth.sightings.add(
      const SeenController(deviceId: 'd-x', name: 'SOMEONE', rssi: -40),
    );
    await pumpEventQueue();
    expect(scan.state.phase, ScanPhase.scanning);

    await bluetooth.sightings.close();
    await started;
    expect(scan.state, const ScanState(phase: ScanPhase.none));
    await scan.close();
  });

  test('the scan failing (Bluetooth went off) ends it: none', () async {
    final scan = cubit();
    final started = scan.start();
    await pumpEventQueue();

    bluetooth.sightings.addError(const BluetoothFailure('scan'));
    await bluetooth.sightings.close();
    await started;

    expect(scan.state.phase, ScanPhase.none);
    await scan.close();
  });

  test('never synced: none, without scanning', () async {
    when(sync.validity).thenAnswer((_) async => null);
    final scan = cubit();

    await scan.start();

    expect(scan.state.phase, ScanPhase.none);
    expect(bluetooth.scans, 0);
    await scan.close();
  });

  test('"Buscar de nuevo" starts over', () async {
    final scan = cubit();
    final first = scan.start();
    await pumpEventQueue();
    await bluetooth.sightings.close();
    await first;
    expect(scan.state.phase, ScanPhase.none);

    final again = scan.start();
    await pumpEventQueue();
    expect(scan.state, const ScanState());
    expect(bluetooth.scans, 2);

    bluetooth.sightings.add(_seenLobby);
    await bluetooth.sightings.close();
    await again;
    expect(scan.state.phase, ScanPhase.found);
    await scan.close();
  });

  test('back from an opening: the gates found, checked again with what the '
      'phone knows now', () async {
    final scan = cubit();
    final started = scan.start();
    await pumpEventQueue();
    bluetooth.sightings.add(_seenLobby);
    await bluetooth.sightings.close();
    await started;
    expect(
      scan.state.nearby.single.gates.single.decision,
      isA<AccessGranted>(),
    );

    when(opening.memberships)
        .thenAnswer((_) async => [_membership.copyWith(suspended: true)]);
    await scan.reevaluate();

    expect(scan.state.phase, ScanPhase.found);
    expect(
      scan.state.nearby.single.gates.single.decision,
      const AccessDenied(DenialReason.membershipSuspended),
    );
    await scan.close();
  });

  test('closing (Cancelar) stops the scan', () async {
    final scan = cubit();
    unawaited(scan.start());
    await pumpEventQueue();

    await scan.close();

    expect(bluetooth.sightings.hasListener, isFalse);
  });

  test('two quick "Buscar de nuevo": one search, the latest', () async {
    final scan = cubit();
    final first = scan.start();
    final second = scan.start();
    await pumpEventQueue();

    expect(bluetooth.scans, 1);
    await first;

    bluetooth.sightings.add(_seenLobby);
    await pumpEventQueue();
    expect(scan.state.phase, ScanPhase.found);

    await bluetooth.sightings.close();
    await second;
    await scan.close();
  });

  test('closed while getting ready: no search, no state after close', () async {
    final scan = cubit();
    final started = scan.start();
    await scan.close();
    await started;

    expect(bluetooth.scans, 0);
    expect([for (final c in bluetooth.all) c.hasListener], everyElement(false));
  });
}
