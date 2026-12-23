import 'package:drift/drift.dart';

part 'app_database.g.dart';

// What `GET /app/sync` returns, kept on the phone so gates open without
// internet for `validityDays`. Each sync replaces it all.
//
// Fields the API sends as enums (role, schedule mode, day, service, restricted
// at) are stored as the API's raw strings: a value newer than the app survives
// here and is mapped to the domain when read.
//
// Controller secrets are NOT here: they live in secure storage
// (`ControllerSecretStore`), since this database isn't encrypted.

/// One per unit the person belongs to, in the order the API returns them
/// (building name, then unit label).
class Memberships extends Table {
  TextColumn get id => text()();
  TextColumn get role => text()();
  BoolColumn get suspended => boolean()();

  /// "always" or "scheduled" (only within [ScheduleWindows]).
  TextColumn get scheduleMode => text()();
  TextColumn get unitId => text()();
  TextColumn get unitLabel => text()();
  TextColumn get contractId => text()();
  TextColumn get contractName => text()();

  /// IANA zone the schedule is written in.
  TextColumn get contractTimezone => text()();

  /// The API's order.
  IntColumn get position => integer()();

  /// The contract's limits per role in a unit (suspended members count); null
  /// until the first sync of schema 5.
  IntColumn get maxPrimaryPerUnit => integer().nullable()();
  IntColumn get maxSecondaryPerUnit => integer().nullable()();
  IntColumn get maxEmployeePerUnit => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A membership's weekly windows ("24:00" ends the day).
class ScheduleWindows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get membershipId =>
      text().references(Memberships, #id, onDelete: KeyAction.cascade)();
  TextColumn get dayOfWeek => text()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
}

/// Each gate of the contract and whether this membership may open it.
class GateAccesses extends Table {
  TextColumn get membershipId =>
      text().references(Memberships, #id, onDelete: KeyAction.cascade)();
  TextColumn get gateId => text()();
  TextColumn get name => text()();

  /// "vehicle" or "pedestrian"; null until the first sync that brings it.
  TextColumn get type => text().nullable()();
  BoolColumn get allowed => boolean()();

  /// Widest level that restricts it ("contract", "unit", "membership").
  TextColumn get restrictedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {membershipId, gateId};
}

/// Each service ("ble_open", "remote_open") and whether it's allowed.
class ServiceAccesses extends Table {
  TextColumn get membershipId =>
      text().references(Memberships, #id, onDelete: KeyAction.cascade)();
  TextColumn get service => text()();
  BoolColumn get allowed => boolean()();
  TextColumn get restrictedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {membershipId, service};
}

/// The ESP32 controllers of the person's contracts, found by [bleName].
class Controllers extends Table {
  TextColumn get id => text()();
  TextColumn get contractId => text()();

  /// As the CMS shows it ("Lobby principal"); null until the first sync of
  /// schema 6.
  TextColumn get name => text().nullable()();
  TextColumn get bleName => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The gates each controller opens.
class ControllerGates extends Table {
  TextColumn get controllerId =>
      text().references(Controllers, #id, onDelete: KeyAction.cascade)();
  TextColumn get gateId => text()();

  @override
  Set<Column<Object>> get primaryKey => {controllerId, gateId};
}

/// Who is logged in (`GET /app/auth/me`), refreshed by each sync: Inicio greets
/// them without internet. A single row.
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get fullName => text()();
  TextColumn get phone => text()();

  /// The phone the account is bound to ("Pixel 8"); null when the API
  /// doesn't know its name, or before the first sync of schema 3.
  TextColumn get deviceName => text().nullable()();
  DateTimeColumn get deviceBoundAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Choices made on this phone (e.g. the active contract). A sync keeps them;
/// signing out wipes them.
class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The phone's own settings (e.g. the app's language): they outlive signing
/// out, so the login screen uses them too.
class DeviceSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Attempts to open a gate, waiting to be uploaded to `POST /app/events/batch`
/// (ADR-0003: the event is made on the phone). Syncing and signing out keep
/// them: each is uploaded only while its [userId] is the one logged in.
class PendingEvents extends Table {
  /// The event's id, made on the phone (the command's `eventId`).
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get gateId => text()();
  TextColumn get membershipId => text()();

  /// "entry" or "exit".
  TextColumn get direction => text()();

  /// "granted", "denied" or "failed".
  TextColumn get result => text()();

  /// The API's reason; null when granted.
  TextColumn get reason => text().nullable()();

  /// UTC milliseconds: the same instant the controller was sent (a
  /// `dateTime()` column keeps only seconds).
  IntColumn get occurredAtMs => integer()();

  // As the person saw them at the time (ADR-0003).
  TextColumn get userFullName => text()();
  TextColumn get userPhone => text()();
  TextColumn get unitLabel => text()();
  TextColumn get contractName => text()();
  TextColumn get gateName => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The last successful sync: a single row, written only through
/// `AppDatabase.saveSyncState` (always id 0).
class SyncStates extends Table {
  IntColumn get id => integer()();
  DateTimeColumn get syncedAt => dateTime()();

  /// Bluetooth opens are refused this many days after [syncedAt].
  IntColumn get validityDays => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Memberships,
    ScheduleWindows,
    GateAccesses,
    ServiceAccesses,
    Controllers,
    ControllerGates,
    SyncStates,
    Users,
    Preferences,
    DeviceSettings,
    PendingEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// 2: [Users] and [Preferences]. 3: the bound phone in [Users].
  /// 4: [DeviceSettings]. 5: the contract's limits in [Memberships].
  /// 6: the controllers' names. 7: [PendingEvents]. 8: the gates' type.
  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        // Created as they are now, bound phone included.
        await migrator.createTable(users);
        await migrator.createTable(preferences);
      } else if (from < 3) {
        await migrator.addColumn(users, users.deviceName);
        await migrator.addColumn(users, users.deviceBoundAt);
      }
      if (from < 4) await migrator.createTable(deviceSettings);
      if (from < 5) {
        await migrator.addColumn(memberships, memberships.maxPrimaryPerUnit);
        await migrator.addColumn(memberships, memberships.maxSecondaryPerUnit);
        await migrator.addColumn(memberships, memberships.maxEmployeePerUnit);
      }
      if (from < 6) await migrator.addColumn(controllers, controllers.name);
      if (from < 7) await migrator.createTable(pendingEvents);
      if (from < 8) await migrator.addColumn(gateAccesses, gateAccesses.type);
    },
    // SQLite leaves foreign keys (and so the cascades) off unless asked.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  static const _syncStateId = 0;

  /// Records a successful sync, replacing the previous one.
  Future<void> saveSyncState({
    required DateTime syncedAt,
    required int validityDays,
  }) => into(syncStates).insertOnConflictUpdate(
    SyncStatesCompanion.insert(
      id: const Value(_syncStateId),
      syncedAt: syncedAt,
      validityDays: validityDays,
    ),
  );

  /// The last successful sync, or null if the app never synced.
  Future<SyncState?> syncState() => (select(
    syncStates,
  )..where((state) => state.id.equals(_syncStateId))).getSingleOrNull();

  Future<String?> preference(String key) async => (await (select(
    preferences,
  )..where((row) => row.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setPreference(String key, String value) => into(
    preferences,
  ).insertOnConflictUpdate(PreferencesCompanion.insert(key: key, value: value));

  Future<String?> deviceSetting(String key) async => (await (select(
    deviceSettings,
  )..where((row) => row.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setDeviceSetting(String key, String value) =>
      into(deviceSettings).insertOnConflictUpdate(
        DeviceSettingsCompanion.insert(key: key, value: value),
      );

  /// Everything a sync brings, before it writes the new data. The
  /// [preferences], [deviceSettings] and [pendingEvents] stay.
  Future<void> deleteSyncedData() => transaction(() async {
    for (final table in allTables) {
      if (table == preferences ||
          table == deviceSettings ||
          table == pendingEvents) {
        continue;
      }
      await delete(table).go();
    }
  });

  /// Forgets the session's data (logout, or signed out by the server); the
  /// phone's [deviceSettings] and the [pendingEvents] not uploaded yet stay.
  Future<void> clear() => transaction(() async {
    for (final table in allTables) {
      if (table == deviceSettings || table == pendingEvents) continue;
      await delete(table).go();
    }
  });
}
