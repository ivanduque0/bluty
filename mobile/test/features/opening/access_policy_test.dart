import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/access_policy.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monday 2026-10-05, 10:00 in Bogotá (UTC-5, no daylight saving).
final _mondayTen = DateTime.utc(2026, 10, 5, 15);

const _garage = 'g-garage';
const _gym = 'g-gym';

/// Mon–Fri 7:00–19:00 and Saturday 8:00–13:00 (frame 13).
const _weekdays = [
  ScheduleRule(day: DateTime.monday, startMinute: 420, endMinute: 1140),
  ScheduleRule(day: DateTime.tuesday, startMinute: 420, endMinute: 1140),
  ScheduleRule(day: DateTime.wednesday, startMinute: 420, endMinute: 1140),
  ScheduleRule(day: DateTime.thursday, startMinute: 420, endMinute: 1140),
  ScheduleRule(day: DateTime.friday, startMinute: 420, endMinute: 1140),
  ScheduleRule(day: DateTime.saturday, startMinute: 480, endMinute: 780),
];

OpeningMembership _membership({
  MemberRole role = MemberRole.secondary,
  bool suspended = false,
  ScheduleMode scheduleMode = ScheduleMode.always,
  List<ScheduleRule> schedule = const [],
  String timeZone = 'America/Bogota',
  Map<String, GateAccess>? gates,
  Map<OpeningService, ServiceAccess>? services,
}) => OpeningMembership(
  id: 'm1',
  contractId: 'c1',
  contractName: 'Torres del Parque',
  unitId: 'un1',
  unitLabel: 'Apto 301',
  role: role,
  suspended: suspended,
  scheduleMode: scheduleMode,
  schedule: schedule,
  timeZone: timeZone,
  gates:
      gates ??
      const {
        _garage: GateAccess(name: 'Portón vehicular', allowed: true),
        _gym: GateAccess(name: 'Gimnasio', allowed: true),
      },
  services:
      services ??
      const {
        OpeningService.bluetooth: ServiceAccess(allowed: true),
        OpeningService.internet: ServiceAccess(allowed: true),
      },
);

/// Synced an hour before [now], valid 7 days.
SyncValidity _fresh(DateTime now) => SyncValidity(
  syncedAt: now.subtract(const Duration(hours: 1)),
  validityDays: 7,
);

AccessDecision _evaluate(
  OpeningMembership membership, {
  String gateId = _garage,
  DateTime? now,
  SyncValidity? validity,
}) {
  final at = now ?? _mondayTen;
  return evaluateBluetoothAccess(
    membership: membership,
    gateId: gateId,
    validity: validity ?? _fresh(at),
    now: at,
  );
}

void main() {
  setUpAll(loadTimeZones);

  group('primary members', () {
    test('are always allowed, whatever their schedule says', () {
      expect(
        _evaluate(
          _membership(
            role: MemberRole.primary,
            scheduleMode: ScheduleMode.scheduled,
          ),
        ),
        const AccessGranted(),
      );
    });

    test('are denied when suspended', () {
      expect(
        _evaluate(_membership(role: MemberRole.primary, suspended: true)),
        const AccessDenied(DenialReason.membershipSuspended),
      );
    });
  });

  group('schedules', () {
    final scheduled = _membership(
      scheduleMode: ScheduleMode.scheduled,
      schedule: _weekdays,
    );

    test('"Siempre": allowed at any time', () {
      expect(
        _evaluate(_membership(), now: DateTime.utc(2026, 10, 5, 8)),
        const AccessGranted(),
      );
    });

    test('allowed inside a window, in the contract time zone', () {
      expect(_evaluate(scheduled), const AccessGranted());
    });

    test('the start minute is in, the end minute out', () {
      // 7:00 and 19:00 in Bogotá.
      expect(
        _evaluate(scheduled, now: DateTime.utc(2026, 10, 5, 12)),
        const AccessGranted(),
      );
      expect(
        _evaluate(scheduled, now: DateTime.utc(2026, 10, 6)),
        isA<AccessDenied>(),
      );
    });

    test('uses the contract time zone, not UTC, to decide the day', () {
      // Tuesday 3:30 UTC is Monday 22:30 in Bogotá: no window then.
      final evening = _evaluate(
        _membership(
          scheduleMode: ScheduleMode.scheduled,
          schedule: const [
            ScheduleRule(day: DateTime.tuesday, startMinute: 0, endMinute: 360),
          ],
        ),
        now: DateTime.utc(2026, 10, 6, 3, 30),
      );
      expect(evening, isA<AccessDenied>());
    });

    test('follows daylight saving time changes', () {
      // Dublin moves to IST (UTC+1) at 1:00 UTC on 2026-03-29, a Sunday.
      final dublin = _membership(
        scheduleMode: ScheduleMode.scheduled,
        timeZone: 'Europe/Dublin',
        schedule: const [
          ScheduleRule(day: DateTime.sunday, startMinute: 120, endMinute: 180),
        ],
      );
      // 0:30 UTC is 0:30 local; 1:30 UTC is 2:30 local.
      expect(
        _evaluate(dublin, now: DateTime.utc(2026, 3, 29, 0, 30)),
        isA<AccessDenied>(),
      );
      expect(
        _evaluate(dublin, now: DateTime.utc(2026, 3, 29, 1, 30)),
        const AccessGranted(),
      );
    });

    test('overnight ranges come as two windows, and both work', () {
      final night = _membership(
        scheduleMode: ScheduleMode.scheduled,
        schedule: const [
          ScheduleRule(
            day: DateTime.monday,
            startMinute: 1320,
            endMinute: 1440,
          ),
          ScheduleRule(day: DateTime.tuesday, startMinute: 0, endMinute: 360),
        ],
      );
      // Monday 23:00 and Tuesday 5:00 in Bogotá.
      expect(
        _evaluate(night, now: DateTime.utc(2026, 10, 6, 4)),
        const AccessGranted(),
      );
      expect(
        _evaluate(night, now: DateTime.utc(2026, 10, 6, 10)),
        const AccessGranted(),
      );
    });

    test('outside: denied, saying when the next window starts', () {
      // Monday 20:00 in Bogotá: next is Tuesday 7:00.
      expect(
        _evaluate(scheduled, now: DateTime.utc(2026, 10, 6, 1)),
        const AccessDenied(
          DenialReason.outsideSchedule,
          nextOpening: NextOpening(daysAhead: 1, minute: 420),
        ),
      );
      // Monday 6:00: later today, at 7:00.
      expect(
        _evaluate(scheduled, now: DateTime.utc(2026, 10, 5, 11)),
        const AccessDenied(
          DenialReason.outsideSchedule,
          nextOpening: NextOpening(daysAhead: 0, minute: 420),
        ),
      );
      // Saturday 14:00: next is Monday 7:00.
      expect(
        _evaluate(scheduled, now: DateTime.utc(2026, 10, 10, 19)),
        const AccessDenied(
          DenialReason.outsideSchedule,
          nextOpening: NextOpening(daysAhead: 2, minute: 420),
        ),
      );
    });

    test('a single window earlier today comes back in a week', () {
      final mondays = _membership(
        scheduleMode: ScheduleMode.scheduled,
        schedule: const [
          ScheduleRule(day: DateTime.monday, startMinute: 420, endMinute: 480),
        ],
      );
      expect(
        _evaluate(mondays),
        const AccessDenied(
          DenialReason.outsideSchedule,
          nextOpening: NextOpening(daysAhead: 7, minute: 420),
        ),
      );
    });

    test('"Por horario" without windows: denied, with no next window', () {
      expect(
        _evaluate(_membership(scheduleMode: ScheduleMode.scheduled)),
        const AccessDenied(DenialReason.outsideSchedule),
      );
    });
  });

  group('restrictions', () {
    test('a restricted gate is denied, with the level it was set at; the '
        'others still open', () {
      final restricted = _membership(
        gates: const {
          _garage: GateAccess(
            name: 'Portón vehicular',
            allowed: false,
            restrictedAt: RestrictionLevel.unit,
          ),
          _gym: GateAccess(name: 'Gimnasio', allowed: true),
        },
      );
      expect(
        _evaluate(restricted),
        const AccessDenied(
          DenialReason.gateRestricted,
          level: RestrictionLevel.unit,
        ),
      );
      expect(_evaluate(restricted, gateId: _gym), const AccessGranted());
    });

    test('opening over Bluetooth restricted: denied before the gate', () {
      expect(
        _evaluate(
          _membership(
            services: const {
              OpeningService.bluetooth: ServiceAccess(
                allowed: false,
                restrictedAt: RestrictionLevel.membership,
              ),
            },
            gates: const {
              _garage: GateAccess(
                name: 'Portón vehicular',
                allowed: false,
                restrictedAt: RestrictionLevel.unit,
              ),
            },
          ),
        ),
        const AccessDenied(
          DenialReason.serviceRestricted,
          level: RestrictionLevel.membership,
        ),
      );
    });

    test('opening over the internet restricted: Bluetooth still opens', () {
      expect(
        _evaluate(
          _membership(
            services: const {
              OpeningService.bluetooth: ServiceAccess(allowed: true),
              OpeningService.internet: ServiceAccess(
                allowed: false,
                restrictedAt: RestrictionLevel.unit,
              ),
            },
          ),
        ),
        const AccessGranted(),
      );
    });
  });

  group('the data', () {
    test('expired: denied first of all, even for a primary member', () {
      expect(
        _evaluate(
          _membership(role: MemberRole.primary, suspended: true),
          validity: SyncValidity(
            syncedAt: _mondayTen.subtract(const Duration(days: 8)),
            validityDays: 7,
          ),
        ),
        const AccessDenied(DenialReason.syncExpired),
      );
    });

    test('suspension comes before restrictions and schedules', () {
      expect(
        _evaluate(
          _membership(
            suspended: true,
            scheduleMode: ScheduleMode.scheduled,
            services: const {
              OpeningService.bluetooth: ServiceAccess(
                allowed: false,
                restrictedAt: RestrictionLevel.unit,
              ),
            },
          ),
        ),
        const AccessDenied(DenialReason.membershipSuspended),
      );
    });
  });

  group('fails closed on what it does not know', () {
    test('a gate not in the membership: not in the contract', () {
      expect(
        _evaluate(_membership(), gateId: 'elsewhere'),
        const AccessDenied(DenialReason.gateNotInContract),
      );
    });

    test('no row for opening over Bluetooth: restricted', () {
      expect(
        _evaluate(_membership(services: const {})),
        const AccessDenied(DenialReason.serviceRestricted),
      );
    });

    test('a role this version does not know', () {
      expect(
        _evaluate(_membership(role: MemberRole.unknown)),
        const AccessDenied(DenialReason.invalidRole),
      );
    });

    test('a schedule mode this version does not know', () {
      expect(
        _evaluate(_membership(scheduleMode: ScheduleMode.unknown)),
        const AccessDenied(DenialReason.invalidScheduleMode),
      );
    });

    test('a time zone it does not know', () {
      expect(
        _evaluate(
          _membership(
            scheduleMode: ScheduleMode.scheduled,
            schedule: _weekdays,
            timeZone: 'Mars/Olympus_Mons',
          ),
        ),
        const AccessDenied(DenialReason.unknownTimeZone),
      );
    });
  });

  group('more cases', () {
    test('employees follow their schedule too', () {
      final employee = _membership(
        role: MemberRole.employee,
        scheduleMode: ScheduleMode.scheduled,
        schedule: _weekdays,
      );
      expect(_evaluate(employee), const AccessGranted());
      expect(
        _evaluate(employee, now: DateTime.utc(2026, 10, 6, 1)),
        isA<AccessDenied>(),
      );
    });

    test('several windows on the same day; a day without any', () {
      final split = _membership(
        scheduleMode: ScheduleMode.scheduled,
        schedule: const [
          ScheduleRule(day: DateTime.monday, startMinute: 420, endMinute: 540),
          ScheduleRule(day: DateTime.monday, startMinute: 840, endMinute: 1080),
        ],
      );
      // Monday 15:00 in Bogotá: the second window.
      expect(
        _evaluate(split, now: DateTime.utc(2026, 10, 5, 20)),
        const AccessGranted(),
      );
      // Monday 10:00: between them; the next is at 14:00 today.
      expect(
        _evaluate(split),
        const AccessDenied(
          DenialReason.outsideSchedule,
          nextOpening: NextOpening(daysAhead: 0, minute: 840),
        ),
      );
      // Tuesday 10:00: no windows that day; next Monday at 7:00.
      expect(
        _evaluate(split, now: DateTime.utc(2026, 10, 6, 15)),
        const AccessDenied(
          DenialReason.outsideSchedule,
          nextOpening: NextOpening(daysAhead: 6, minute: 420),
        ),
      );
    });

    test('every zone the CMS offers works, old names and UTC included', () {
      // The CMS lists `Intl.supportedValuesOf('timeZone')`, which keeps old
      // names: Amsterdam is 10:00 at 8:00 UTC in October (CEST), Calcutta
      // 13:30, and UTC itself 8:00.
      for (final (zone, minute) in [
        ('Europe/Amsterdam', 600),
        ('Asia/Calcutta', 810),
        ('America/Buenos_Aires', 300),
        ('UTC', 480),
        ('US/Eastern', 240),
      ]) {
        final at = _membership(
          scheduleMode: ScheduleMode.scheduled,
          timeZone: zone,
          schedule: [
            ScheduleRule(
              day: DateTime.monday,
              startMinute: minute,
              endMinute: minute + 1,
            ),
          ],
        );
        expect(
          _evaluate(at, now: DateTime.utc(2026, 10, 5, 8)),
          const AccessGranted(),
          reason: zone,
        );
      }
    });

    test('a zone name in other capitals is the same zone', () {
      expect(
        _evaluate(
          _membership(
            scheduleMode: ScheduleMode.scheduled,
            schedule: _weekdays,
            timeZone: 'america/bogota',
          ),
        ),
        const AccessGranted(),
      );
    });
  });
}
