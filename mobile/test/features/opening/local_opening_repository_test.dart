import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/data/local_opening_repository.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecrets extends Mock implements ControllerSecretStore;

void main() {
  late AppDatabase db;
  late LocalOpeningRepository repository;
  late _MockSecrets secrets;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    secrets = _MockSecrets();
    repository = LocalOpeningRepository(db, secrets);
  });
  tearDown(() => db.close());

  Future<void> membership(
    String id, {
    String role = 'secondary',
    bool suspended = false,
    String scheduleMode = 'scheduled',
    int position = 0,
  }) => db
      .into(db.memberships)
      .insert(
        MembershipsCompanion.insert(
          id: id,
          role: role,
          suspended: suspended,
          scheduleMode: scheduleMode,
          unitId: 'un-$id',
          unitLabel: 'Apto $id',
          contractId: 'c-$id',
          contractName: 'Building $id',
          contractTimezone: 'America/Caracas',
          position: position,
        ),
      );

  test('nothing before the first sync', () async {
    expect(await repository.memberships(), isEmpty);
  });

  test(
    'reads each membership as the rules need it, in the API order',
    () async {
      await membership(
        'm2',
        position: 1,
        role: 'primary',
        scheduleMode: 'always',
      );
      await membership('m1', suspended: true);
      for (final (day, start, end) in [
        ('monday', '07:00', '19:00'),
        ('tuesday', '22:00', '24:00'),
      ]) {
        await db
            .into(db.scheduleWindows)
            .insert(
              ScheduleWindowsCompanion.insert(
                membershipId: 'm1',
                dayOfWeek: day,
                startTime: start,
                endTime: end,
              ),
            );
      }
      for (final (gate, name, type, allowed, level) in [
        ('g1', 'Portón vehicular', 'vehicle', true, null),
        ('g2', 'Gimnasio', 'pedestrian', false, 'unit'),
        // Synced before gates had a type, and one this version doesn't know.
        ('g3', 'Piscina', null, true, null),
        ('g4', 'Muelle', 'boat', true, null),
      ]) {
        await db
            .into(db.gateAccesses)
            .insert(
              GateAccessesCompanion.insert(
                membershipId: 'm1',
                gateId: gate,
                name: name,
                type: Value(type),
                allowed: allowed,
                restrictedAt: Value(level),
              ),
            );
      }
      for (final (service, allowed, level) in [
        ('ble_open', false, 'membership'),
        ('remote_open', true, null),
      ]) {
        await db
            .into(db.serviceAccesses)
            .insert(
              ServiceAccessesCompanion.insert(
                membershipId: 'm1',
                service: service,
                allowed: allowed,
                restrictedAt: Value(level),
              ),
            );
      }

      final memberships = await repository.memberships();

      expect([for (final m in memberships) m.id], ['m1', 'm2']);
      expect(
        memberships.first,
        const OpeningMembership(
          id: 'm1',
          contractId: 'c-m1',
          contractName: 'Building m1',
          unitId: 'un-m1',
          unitLabel: 'Apto m1',
          role: MemberRole.secondary,
          suspended: true,
          scheduleMode: ScheduleMode.scheduled,
          schedule: [
            ScheduleRule(
              day: DateTime.monday,
              startMinute: 420,
              endMinute: 1140,
            ),
            ScheduleRule(
              day: DateTime.tuesday,
              startMinute: 1320,
              endMinute: 1440,
            ),
          ],
          timeZone: 'America/Caracas',
          gates: {
            'g1': GateAccess(
              name: 'Portón vehicular',
              type: GateType.vehicle,
              allowed: true,
            ),
            'g3': GateAccess(name: 'Piscina', allowed: true),
            'g4': GateAccess(name: 'Muelle', allowed: true),
            'g2': GateAccess(
              name: 'Gimnasio',
              type: GateType.pedestrian,
              allowed: false,
              restrictedAt: RestrictionLevel.unit,
            ),
          },
          services: {
            OpeningService.bluetooth: ServiceAccess(
              allowed: false,
              restrictedAt: RestrictionLevel.membership,
            ),
            OpeningService.internet: ServiceAccess(allowed: true),
          },
        ),
      );
      expect(
        (memberships.last.role, memberships.last.scheduleMode),
        (MemberRole.primary, ScheduleMode.always),
      );
    },
  );

  test(
    'values this version does not know stay unknown, so the rules deny',
    () async {
      await membership('m1', role: 'unknown', scheduleMode: 'unknown');
      await db
          .into(db.gateAccesses)
          .insert(
            GateAccessesCompanion.insert(
              membershipId: 'm1',
              gateId: 'g1',
              name: 'Portón',
              allowed: false,
              restrictedAt: const Value('unknown'),
            ),
          );
      await db
          .into(db.scheduleWindows)
          .insert(
            ScheduleWindowsCompanion.insert(
              membershipId: 'm1',
              dayOfWeek: 'someday',
              startTime: '07:00',
              endTime: '19:00',
            ),
          );

      final m1 = (await repository.memberships()).single;

      expect(m1.role, MemberRole.unknown);
      expect(m1.scheduleMode, ScheduleMode.unknown);
      expect(m1.gates['g1']?.restrictedAt, RestrictionLevel.unknown);
      // An unknown day can't widen access: the window is left out.
      expect(m1.schedule, isEmpty);
    },
  );

  test(
    "a window with a time it can't read is left out, not the rest",
    () async {
      await membership('m1');
      for (final (start, end) in [
        ('07:00:00', '19:00'),
        ('7h', '19:00'),
        ('08:00', '12:00'),
      ]) {
        await db
            .into(db.scheduleWindows)
            .insert(
              ScheduleWindowsCompanion.insert(
                membershipId: 'm1',
                dayOfWeek: 'monday',
                startTime: start,
                endTime: end,
              ),
            );
      }

      final m1 = (await repository.memberships()).single;

      expect(m1.schedule, const [
        ScheduleRule(day: DateTime.monday, startMinute: 480, endMinute: 720),
      ]);
    },
  );

  group('controllers', () {
    test('none before the first sync', () async {
      expect(await repository.controllers(), isEmpty);
    });

    test('each with its name, bluetooth name and gates', () async {
      await db
          .into(db.controllers)
          .insert(
            ControllersCompanion.insert(
              id: 'ctl-social',
              contractId: 'c-1',
              name: const Value('Área social'),
              bleName: 'BLUTY-BBBBBBBBBBBB',
            ),
          );
      await db
          .into(db.controllers)
          .insert(
            ControllersCompanion.insert(
              id: 'ctl-lobby',
              contractId: 'c-1',
              bleName: 'BLUTY-AAAAAAAAAAAA',
            ),
          );
      for (final (controllerId, gateId) in [
        ('ctl-lobby', 'g-walk'),
        ('ctl-social', 'g-gym'),
        ('ctl-lobby', 'g-car'),
      ]) {
        await db
            .into(db.controllerGates)
            .insert(
              ControllerGatesCompanion.insert(
                controllerId: controllerId,
                gateId: gateId,
              ),
            );
      }

      expect(await repository.controllers(), const [
        KnownController(
          id: 'ctl-lobby',
          contractId: 'c-1',
          name: null,
          bleName: 'BLUTY-AAAAAAAAAAAA',
          gateIds: ['g-car', 'g-walk'],
        ),
        KnownController(
          id: 'ctl-social',
          contractId: 'c-1',
          name: 'Área social',
          bleName: 'BLUTY-BBBBBBBBBBBB',
          gateIds: ['g-gym'],
        ),
      ]);
    });
  });

  group('controller keys', () {
    test("a controller's key, from the secure store", () async {
      when(() => secrets.read('ctl-lobby')).thenAnswer((_) async => 'key-1');

      expect(await repository.controllerSecret('ctl-lobby'), 'key-1');
    });

    test('none for a controller not synced', () async {
      when(() => secrets.read('ctl-x')).thenAnswer((_) async => null);

      expect(await repository.controllerSecret('ctl-x'), isNull);
    });
  });
}
