import 'package:bluty/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

MembershipsCompanion _membership(String id) => MembershipsCompanion.insert(
  id: id,
  role: 'primary',
  suspended: false,
  scheduleMode: 'always',
  unitId: 'un1',
  unitLabel: 'Apto 301',
  contractId: 'c1',
  contractName: 'Torres del Parque',
  contractTimezone: 'America/Caracas',
  position: 0,
);

/// `memberships` as schemas 1 to 4 had it (before the contract's limits): the
/// raw databases the upgrade tests start from need it, like a real one.
const _membershipsBeforeSchema5 =
    'CREATE TABLE memberships (id TEXT NOT NULL PRIMARY KEY, '
    'role TEXT NOT NULL, suspended INTEGER NOT NULL, '
    'schedule_mode TEXT NOT NULL, unit_id TEXT NOT NULL, '
    'unit_label TEXT NOT NULL, contract_id TEXT NOT NULL, '
    'contract_name TEXT NOT NULL, contract_timezone TEXT NOT NULL, '
    'position INTEGER NOT NULL)';

/// `memberships` as schema 5 has it (with the contract's limits).
const _membershipsSchema5 =
    'CREATE TABLE memberships (id TEXT NOT NULL PRIMARY KEY, '
    'role TEXT NOT NULL, suspended INTEGER NOT NULL, '
    'schedule_mode TEXT NOT NULL, unit_id TEXT NOT NULL, '
    'unit_label TEXT NOT NULL, contract_id TEXT NOT NULL, '
    'contract_name TEXT NOT NULL, contract_timezone TEXT NOT NULL, '
    'position INTEGER NOT NULL, max_primary_per_unit INTEGER, '
    'max_secondary_per_unit INTEGER, max_employee_per_unit INTEGER)';

/// `controllers` as schemas 1 to 5 had it (before their name).
const _controllersBeforeSchema6 =
    'CREATE TABLE controllers (id TEXT NOT NULL PRIMARY KEY, '
    'contract_id TEXT NOT NULL, ble_name TEXT NOT NULL)';

/// `controllers` as schema 6 has it (with their name).
const _controllersSchema6 =
    'CREATE TABLE controllers (id TEXT NOT NULL PRIMARY KEY, '
    'contract_id TEXT NOT NULL, name TEXT, ble_name TEXT NOT NULL)';

/// `gate_accesses` as schemas 1 to 7 had it (before the gates' type).
const _gateAccessesBeforeSchema8 =
    'CREATE TABLE gate_accesses (membership_id TEXT NOT NULL REFERENCES '
    'memberships (id) ON DELETE CASCADE, gate_id TEXT NOT NULL, '
    'name TEXT NOT NULL, allowed INTEGER NOT NULL, restricted_at TEXT, '
    'PRIMARY KEY (membership_id, gate_id))';

PendingEventsCompanion _pendingEvent(String id) =>
    PendingEventsCompanion.insert(
      id: id,
      userId: 'u1',
      gateId: 'g1',
      membershipId: 'm1',
      direction: 'entry',
      result: 'granted',
      occurredAtMs: DateTime.utc(
        2026,
        10,
        20,
        18,
        42,
        7,
        123,
      ).millisecondsSinceEpoch,
      userFullName: 'María Pérez',
      userPhone: '+584121234567',
      unitLabel: 'Apto 301',
      contractName: 'Torres del Parque',
      gateName: 'Main gate',
    );

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> seed() async {
    await db.into(db.memberships).insert(_membership('m1'));
    await db
        .into(db.scheduleWindows)
        .insert(
          ScheduleWindowsCompanion.insert(
            membershipId: 'm1',
            dayOfWeek: 'monday',
            startTime: '08:00',
            endTime: '18:00',
          ),
        );
    await db
        .into(db.gateAccesses)
        .insert(
          GateAccessesCompanion.insert(
            membershipId: 'm1',
            gateId: 'g1',
            name: 'Main gate',
            allowed: true,
          ),
        );
    await db
        .into(db.serviceAccesses)
        .insert(
          ServiceAccessesCompanion.insert(
            membershipId: 'm1',
            service: 'ble_open',
            allowed: false,
            restrictedAt: const Value('unit'),
          ),
        );
    await db
        .into(db.controllers)
        .insert(
          ControllersCompanion.insert(
            id: 'ctl1',
            contractId: 'c1',
            bleName: 'BLUTY-01',
          ),
        );
    await db
        .into(db.controllerGates)
        .insert(
          ControllerGatesCompanion.insert(controllerId: 'ctl1', gateId: 'g1'),
        );
    await db.saveSyncState(
      syncedAt: DateTime.utc(2026, 10, 18),
      validityDays: 7,
    );
  }

  test('stores everything the sync returns', () async {
    await seed();

    expect(await db.select(db.memberships).get(), hasLength(1));
    final window = await db.select(db.scheduleWindows).getSingle();
    expect(
      (window.dayOfWeek, window.startTime, window.endTime),
      ('monday', '08:00', '18:00'),
    );
    final service = await db.select(db.serviceAccesses).getSingle();
    expect((service.allowed, service.restrictedAt), (false, 'unit'));
    expect((await db.select(db.controllers).getSingle()).bleName, 'BLUTY-01');
    expect(
      (await db.syncState())?.syncedAt.toUtc(),
      DateTime.utc(2026, 10, 18),
    );
  });

  test('a membership takes its schedule and access with it', () async {
    await seed();

    await db.delete(db.memberships).go();

    expect(await db.select(db.scheduleWindows).get(), isEmpty);
    expect(await db.select(db.gateAccesses).get(), isEmpty);
    expect(await db.select(db.serviceAccesses).get(), isEmpty);
  });

  test('a controller takes its gates with it', () async {
    await seed();

    await db.delete(db.controllers).go();

    expect(await db.select(db.controllerGates).get(), isEmpty);
  });

  test('the app has no sync state until it first syncs', () async {
    expect(await db.syncState(), isNull);
  });

  test('keeps a single sync state', () async {
    await seed();

    await db.saveSyncState(
      syncedAt: DateTime.utc(2026, 10, 19),
      validityDays: 5,
    );

    final states = await db.select(db.syncStates).get();
    expect(states, hasLength(1));
    final state = await db.syncState();
    expect(state?.syncedAt.toUtc(), DateTime.utc(2026, 10, 19));
    expect(state?.validityDays, 5);
  });

  test('replacing the synced data keeps the preferences', () async {
    await seed();
    await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            id: 'u1',
            fullName: 'María Pérez',
            phone: '+584121234567',
          ),
        );
    await db.setPreference('active_membership_id', 'm1');

    await db.deleteSyncedData();

    for (final table in db.allTables) {
      if (table == db.preferences) continue;
      expect(
        await db.select(table).get(),
        isEmpty,
        reason: table.actualTableName,
      );
    }
    expect(await db.preference('active_membership_id'), 'm1');
  });

  test('a preference is replaced, not duplicated', () async {
    await db.setPreference('active_membership_id', 'm1');
    await db.setPreference('active_membership_id', 'm2');

    expect(await db.preference('active_membership_id'), 'm2');
    expect(await db.select(db.preferences).get(), hasLength(1));
    expect(await db.preference('missing'), isNull);
  });

  test('upgrading from schema 2 keeps who is logged in and adds the bound '
      'phone', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_membershipsBeforeSchema5)
          ..execute(_controllersBeforeSchema6)
          ..execute(_gateAccessesBeforeSchema8)
          ..execute(
            'CREATE TABLE users (id TEXT NOT NULL PRIMARY KEY, '
            'full_name TEXT NOT NULL, phone TEXT NOT NULL)',
          )
          ..execute(
            "INSERT INTO users VALUES ('u1', 'María Pérez', '+584121234567')",
          )
          ..userVersion = 2,
      ),
    );

    final user = await db.select(db.users).getSingle();

    expect((user.id, user.fullName), ('u1', 'María Pérez'));
    expect((user.deviceName, user.deviceBoundAt), (null, null));
  });

  test("the phone's own settings survive signing out and syncing", () async {
    await db.setDeviceSetting('language', 'en');

    await db.deleteSyncedData();
    await db.clear();

    expect(await db.deviceSetting('language'), 'en');
    expect(await db.deviceSetting('missing'), isNull);
  });

  test('upgrading from schema 4 adds the contract limits, unknown until the '
      'next sync', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_membershipsBeforeSchema5)
          ..execute(_controllersBeforeSchema6)
          ..execute(_gateAccessesBeforeSchema8)
          ..execute(
            "INSERT INTO memberships VALUES ('m1', 'primary', 0, 'always', "
            "'un1', 'Apto 301', 'c1', 'Torres del Parque', "
            "'America/Caracas', 0)",
          )
          ..userVersion = 4,
      ),
    );

    final membership = await db.select(db.memberships).getSingle();

    expect(membership.unitLabel, 'Apto 301');
    expect(
      (
        membership.maxPrimaryPerUnit,
        membership.maxSecondaryPerUnit,
        membership.maxEmployeePerUnit,
      ),
      (null, null, null),
    );
  });

  test("upgrading from schema 5 adds the controllers' names, unknown until "
      'the next sync', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_membershipsSchema5)
          ..execute(_controllersBeforeSchema6)
          ..execute(_gateAccessesBeforeSchema8)
          ..execute(
            "INSERT INTO controllers VALUES ('ctl1', 'c1', 'BLUTY-AAA')",
          )
          ..userVersion = 5,
      ),
    );

    final controller = await db.select(db.controllers).getSingle();

    expect((controller.bleName, controller.name), ('BLUTY-AAA', null));
  });

  test('upgrading from schema 6 adds an empty queue of attempts', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_membershipsSchema5)
          ..execute(_controllersSchema6)
          ..execute(_gateAccessesBeforeSchema8)
          ..userVersion = 6,
      ),
    );

    expect(await db.select(db.pendingEvents).get(), isEmpty);
    await db.into(db.pendingEvents).insert(_pendingEvent('e1'));
    expect(await db.select(db.pendingEvents).get(), hasLength(1));
  });

  test("upgrading from schema 7 adds the gates' type, unknown until the next "
      'sync, and keeps the queue', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_membershipsSchema5)
          ..execute(_controllersSchema6)
          ..execute(_gateAccessesBeforeSchema8)
          ..execute(
            "INSERT INTO memberships VALUES ('m1', 'primary', 0, 'always', "
            "'un1', 'Apto 301', 'c1', 'Torres del Parque', "
            "'America/Caracas', 0, 2, 4, 3)",
          )
          ..execute(
            "INSERT INTO gate_accesses VALUES ('m1', 'g1', 'Garage', 1, NULL)",
          )
          ..userVersion = 7,
      ),
    );

    final gate = await db.select(db.gateAccesses).getSingle();

    expect((gate.name, gate.allowed, gate.type), ('Garage', true, null));
  });

  test('the queue of attempts survives signing out and syncing, to the '
      'millisecond', () async {
    await db.into(db.pendingEvents).insert(_pendingEvent('e1'));

    await db.deleteSyncedData();
    await db.clear();

    final event = await db.select(db.pendingEvents).getSingle();
    expect(event.id, 'e1');
    expect(
      DateTime.fromMillisecondsSinceEpoch(event.occurredAtMs, isUtc: true),
      DateTime.utc(2026, 10, 20, 18, 42, 7, 123),
    );
  });

  test('upgrading from schema 3 adds the phone settings', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_membershipsBeforeSchema5)
          ..execute(_controllersBeforeSchema6)
          ..execute(_gateAccessesBeforeSchema8)
          ..userVersion = 3,
      ),
    );

    await db.setDeviceSetting('language', 'es');

    expect(await db.deviceSetting('language'), 'es');
  });

  test('clear wipes every table but the phone settings and the queue of '
      'attempts', () async {
    await seed();
    await db.setPreference('active_membership_id', 'm1');

    await db.clear();

    for (final table in db.allTables) {
      if (table == db.deviceSettings || table == db.pendingEvents) continue;
      expect(
        await db.select(table).get(),
        isEmpty,
        reason: table.actualTableName,
      );
    }
  });
}
