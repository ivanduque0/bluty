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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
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

  /// Forgets everything (logout, or signed out by the server).
  Future<void> clear() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
