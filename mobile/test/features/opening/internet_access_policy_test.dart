import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/access_policy.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monday 2026-10-05, 10:00 in Bogotá (UTC-5).
final _mondayTen = DateTime.utc(2026, 10, 5, 15);

OpeningMembership _membership({
  bool suspended = false,
  MemberRole role = MemberRole.primary,
  ScheduleMode scheduleMode = ScheduleMode.always,
  Map<String, GateAccess> gates = const {
    'g-car': GateAccess(name: 'Portón vehicular', allowed: true),
  },
  Map<OpeningService, ServiceAccess> services = const {
    OpeningService.bluetooth: ServiceAccess(allowed: true),
    OpeningService.internet: ServiceAccess(allowed: true),
  },
}) => OpeningMembership(
  id: 'm1',
  contractId: 'c1',
  contractName: 'Torres del Parque',
  unitId: 'un1',
  unitLabel: 'Apto 301',
  role: role,
  suspended: suspended,
  scheduleMode: scheduleMode,
  schedule: const [],
  timeZone: 'America/Bogota',
  gates: gates,
  services: services,
);

AccessDecision _internet(OpeningMembership membership, {String? gate}) =>
    evaluateInternetAccess(
      membership: membership,
      gateId: gate ?? 'g-car',
      now: _mondayTen,
    );

void main() {
  setUpAll(loadTimeZones);

  test('an allowed gate is granted', () {
    expect(_internet(_membership()), const AccessGranted());
  });

  test('the internet service restricted greys it out, with its level', () {
    final membership = _membership(
      services: const {
        OpeningService.bluetooth: ServiceAccess(allowed: true),
        OpeningService.internet: ServiceAccess(
          allowed: false,
          restrictedAt: RestrictionLevel.unit,
        ),
      },
    );

    expect(
      _internet(membership),
      const AccessDenied(
        DenialReason.serviceRestricted,
        level: RestrictionLevel.unit,
      ),
    );
  });

  test('the internet service unknown fails closed', () {
    final membership = _membership(
      services: const {OpeningService.bluetooth: ServiceAccess(allowed: true)},
    );

    expect(
      _internet(membership),
      const AccessDenied(DenialReason.serviceRestricted),
    );
  });

  test("Bluetooth restricted alone doesn't grey out the internet", () {
    final membership = _membership(
      services: const {
        OpeningService.bluetooth: ServiceAccess(allowed: false),
        OpeningService.internet: ServiceAccess(allowed: true),
      },
    );

    expect(_internet(membership), const AccessGranted());
  });

  test('a gate restriction greys it out, with its level', () {
    final membership = _membership(
      gates: const {
        'g-car': GateAccess(
          name: 'Portón vehicular',
          allowed: false,
          restrictedAt: RestrictionLevel.contract,
        ),
      },
    );

    expect(
      _internet(membership),
      const AccessDenied(
        DenialReason.gateRestricted,
        level: RestrictionLevel.contract,
      ),
    );
  });

  test('a suspended membership greys every gate out', () {
    expect(
      _internet(_membership(suspended: true)),
      const AccessDenied(DenialReason.membershipSuspended),
    );
  });

  test("a gate the data doesn't know: not in the contract", () {
    expect(
      _internet(_membership(), gate: 'g-other'),
      const AccessDenied(DenialReason.gateNotInContract),
    );
  });

  test('outside the schedule greys it out too', () {
    expect(
      _internet(
        _membership(
          role: MemberRole.secondary,
          scheduleMode: ScheduleMode.scheduled,
        ),
      ),
      isA<AccessDenied>().having(
        (d) => d.reason,
        'reason',
        DenialReason.outsideSchedule,
      ),
    );
  });

  test('expired data never greys it out: the backend decides with current '
      'data (unlike Bluetooth)', () {
    final expired = SyncValidity(
      syncedAt: _mondayTen.subtract(const Duration(days: 30)),
      validityDays: 7,
    );
    final membership = _membership();

    expect(_internet(membership), const AccessGranted());
    expect(
      evaluateBluetoothAccess(
        membership: membership,
        gateId: 'g-car',
        validity: expired,
        now: _mondayTen,
      ),
      const AccessDenied(DenialReason.syncExpired),
    );
  });
}
