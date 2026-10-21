import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 10, 5, 15);

OpeningMembership _membership(
  String id, {
  String contractId = 'torres',
  String contractName = 'Torres del Parque',
  MemberRole role = MemberRole.primary,
  bool suspended = false,
  Map<String, GateAccess> gates = const {
    'g-car': GateAccess(name: 'Portón vehicular', allowed: true),
    'g-walk': GateAccess(name: 'Puerta peatonal', allowed: true),
    'g-gym': GateAccess(
      name: 'Gimnasio',
      allowed: false,
      restrictedAt: RestrictionLevel.unit,
    ),
  },
}) => OpeningMembership(
  id: id,
  contractId: contractId,
  contractName: contractName,
  unitId: 'un-$id',
  unitLabel: 'Apto $id',
  role: role,
  suspended: suspended,
  scheduleMode: ScheduleMode.always,
  schedule: const [],
  timeZone: 'America/Bogota',
  gates: gates,
  services: const {OpeningService.bluetooth: ServiceAccess(allowed: true)},
);

const _lobby = KnownController(
  id: 'ctl-lobby',
  contractId: 'torres',
  name: 'Lobby principal',
  bleName: 'BLUTY-AAAAAAAAAAAA',
  gateIds: ['g-car', 'g-walk'],
);
const _social = KnownController(
  id: 'ctl-social',
  contractId: 'torres',
  name: 'Área social',
  bleName: 'BLUTY-BBBBBBBBBBBB',
  gateIds: ['g-gym'],
);

SeenController _seen(String deviceId, String? name, int? rssi) =>
    SeenController(deviceId: deviceId, name: name, rssi: rssi);

List<NearbyController> _nearby(
  List<SeenController> seen, {
  List<OpeningMembership>? memberships,
  List<KnownController> controllers = const [_lobby, _social],
}) => nearbyAccesses(
  seen: seen,
  controllers: controllers,
  memberships: memberships ?? [_membership('m1')],
  validity: SyncValidity(
    syncedAt: _now.subtract(const Duration(hours: 1)),
    validityDays: 7,
  ),
  now: _now,
);

void main() {
  setUpAll(loadTimeZones);

  test('only the controllers it knows from the sync, strongest first, each '
      'with its gates and whether they open (frame 08)', () {
    final nearby = _nearby([
      _seen('d-social', 'BLUTY-BBBBBBBBBBBB', -70),
      _seen('d-other', 'SOMEONE-ELSES', -40),
      _seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50),
    ]);

    expect(
      [for (final c in nearby) c.name],
      ['Lobby principal', 'Área social'],
    );
    final lobby = nearby.first;
    expect(
      (lobby.controllerId, lobby.contractName, lobby.signal),
      ('ctl-lobby', 'Torres del Parque', Signal.strong),
    );
    // The device to connect to, as seen.
    expect(lobby.deviceId, 'd-lobby');
    expect(
      [for (final g in lobby.gates) (g.gateId, g.name, g.membershipId)],
      [
        ('g-car', 'Portón vehicular', 'm1'),
        ('g-walk', 'Puerta peatonal', 'm1'),
      ],
    );
    expect(lobby.gates.first.decision, const AccessGranted());
    expect(
      nearby.last.gates.single.decision,
      const AccessDenied(
        DenialReason.gateRestricted,
        level: RestrictionLevel.unit,
      ),
    );
    expect(nearby.last.signal, Signal.medium);
  });

  test('how many gates nearby open', () {
    expect(
      openableCount(
        _nearby([
          _seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50),
          _seen('d-social', 'BLUTY-BBBBBBBBBBBB', -70),
        ]),
      ),
      2,
    );
  });

  test('nothing it knows nearby: nothing', () {
    expect(_nearby([_seen('d-other', 'SOMEONE-ELSES', -40)]), isEmpty);
    expect(_nearby([]), isEmpty);
  });

  test('the signal: strong, medium, weak, or unknown', () {
    expect(
      [
        for (final rssi in [-45, -60, -61, -75, -76, -95, null]) signalOf(rssi),
      ],
      [
        Signal.strong,
        Signal.strong,
        Signal.medium,
        Signal.medium,
        Signal.weak,
        Signal.weak,
        null,
      ],
    );
  });

  test('a gate opens with the membership that may open it', () {
    final nearby = _nearby(
      [_seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50)],
      memberships: [_membership('m1', suspended: true), _membership('m2')],
    );

    expect(nearby.single.gates.first.membershipId, 'm2');
    expect(nearby.single.gates.first.decision, const AccessGranted());
  });

  test('when none may, the first one says why', () {
    final nearby = _nearby(
      [_seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50)],
      memberships: [
        _membership('m1', suspended: true),
        _membership('m2', suspended: true),
      ],
    );

    expect(nearby.single.gates.first.membershipId, 'm1');
    expect(
      nearby.single.gates.first.decision,
      const AccessDenied(DenialReason.membershipSuspended),
    );
  });

  test("a controller of a contract the person isn't in is left out", () {
    expect(
      _nearby(
        [_seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50)],
        memberships: [_membership('m1', contractId: 'elsewhere')],
      ),
      isEmpty,
    );
  });

  test('a gate no membership knows is left out', () {
    final nearby = _nearby(
      [_seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50)],
      controllers: const [
        KnownController(
          id: 'ctl-lobby',
          contractId: 'torres',
          name: 'Lobby principal',
          bleName: 'BLUTY-AAAAAAAAAAAA',
          gateIds: ['g-car', 'g-ghost'],
        ),
      ],
    );

    expect([for (final g in nearby.single.gates) g.gateId], ['g-car']);
  });

  test(
    'a controller synced before it had a name is titled by its contract',
    () {
      final nearby = _nearby(
        [_seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50)],
        controllers: const [
          KnownController(
            id: 'ctl-lobby',
            contractId: 'torres',
            name: null,
            bleName: 'BLUTY-AAAAAAAAAAAA',
            gateIds: ['g-car'],
          ),
        ],
      );

      expect(nearby.single.name, isNull);
      expect(nearby.single.contractName, 'Torres del Parque');
    },
  );

  group('sightings', () {
    test('the same device seen twice (iOS: first without a name) is one, with '
        'its name and latest signal', () {
      expect(
        mergeSightings([
          _seen('d-lobby', null, -80),
          _seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -55),
          _seen('d-lobby', null, -50),
          _seen('d-social', 'BLUTY-BBBBBBBBBBBB', null),
        ]),
        [
          _seen('d-lobby', 'BLUTY-AAAAAAAAAAAA', -50),
          _seen('d-social', 'BLUTY-BBBBBBBBBBBB', null),
        ],
      );
    });
  });
}
