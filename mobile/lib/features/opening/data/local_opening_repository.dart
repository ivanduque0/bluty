import 'package:bluty/api/generated/models/sync_membership_dto_role.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

/// [OpeningRepository] over the local database the sync writes (and the
/// secure store, for the keys). Values this version doesn't know stay
/// unknown, so the rules deny rather than allow.
@LazySingleton(as: OpeningRepository)
class LocalOpeningRepository implements OpeningRepository {
  LocalOpeningRepository(this._db, this._secrets);

  final AppDatabase _db;
  final ControllerSecretStore _secrets;

  @override
  Future<String?> controllerSecret(String controllerId) =>
      _secrets.read(controllerId);

  /// In one transaction: never half of a sync.
  @override
  Future<List<OpeningMembership>> memberships() => _db.transaction(() async {
    final memberships = await (_db.select(
      _db.memberships,
    )..orderBy([(m) => OrderingTerm(expression: m.position)])).get();
    final windows = await _db.select(_db.scheduleWindows).get();
    final gates = await _db.select(_db.gateAccesses).get();
    final services = await _db.select(_db.serviceAccesses).get();

    return [
      for (final m in memberships)
        OpeningMembership(
          id: m.id,
          contractId: m.contractId,
          contractName: m.contractName,
          unitId: m.unitId,
          unitLabel: m.unitLabel,
          // Stored as the API's text (the sync writes the enum's `json`).
          role: switch (SyncMembershipDtoRole.fromJson(m.role)) {
            SyncMembershipDtoRole.primary => MemberRole.primary,
            SyncMembershipDtoRole.secondary => MemberRole.secondary,
            SyncMembershipDtoRole.employee => MemberRole.employee,
            SyncMembershipDtoRole.$unknown => MemberRole.unknown,
          },
          suspended: m.suspended,
          scheduleMode: switch (m.scheduleMode) {
            'always' => ScheduleMode.always,
            'scheduled' => ScheduleMode.scheduled,
            _ => ScheduleMode.unknown,
          },
          schedule: [
            for (final w in windows)
              if (w.membershipId == m.id) ?_rule(w),
          ],
          timeZone: m.contractTimezone,
          gates: {
            for (final g in gates)
              if (g.membershipId == m.id)
                g.gateId: GateAccess(
                  name: g.name,
                  type: switch (g.type) {
                    'vehicle' => GateType.vehicle,
                    'pedestrian' => GateType.pedestrian,
                    _ => GateType.unknown,
                  },
                  allowed: g.allowed,
                  restrictedAt: _level(g.restrictedAt),
                ),
          },
          services: {
            for (final s in services)
              if (s.membershipId == m.id)
                ?_service(s.service): ServiceAccess(
                  allowed: s.allowed,
                  restrictedAt: _level(s.restrictedAt),
                ),
          },
        ),
    ];
  });

  @override
  Future<List<KnownController>> controllers() => _db.transaction(() async {
    final controllers = await (_db.select(
      _db.controllers,
    )..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    final gates = await (_db.select(
      _db.controllerGates,
    )..orderBy([(g) => OrderingTerm(expression: g.gateId)])).get();

    return [
      for (final c in controllers)
        KnownController(
          id: c.id,
          contractId: c.contractId,
          name: c.name,
          bleName: c.bleName,
          gateIds: [
            for (final g in gates)
              if (g.controllerId == c.id) g.gateId,
          ],
        ),
    ];
  });
}

/// Null for a day or a time this version can't read: leaving the window out
/// can't widen access.
ScheduleRule? _rule(ScheduleWindow window) {
  final day = switch (window.dayOfWeek) {
    'monday' => DateTime.monday,
    'tuesday' => DateTime.tuesday,
    'wednesday' => DateTime.wednesday,
    'thursday' => DateTime.thursday,
    'friday' => DateTime.friday,
    'saturday' => DateTime.saturday,
    'sunday' => DateTime.sunday,
    _ => null,
  };
  final start = _minutes(window.startTime);
  final end = _minutes(window.endTime);
  if (day == null || start == null || end == null) return null;
  return ScheduleRule(day: day, startMinute: start, endMinute: end);
}

/// "HH:mm" to minutes since midnight ("24:00" is 1440); null otherwise.
int? _minutes(String time) {
  final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time);
  if (match == null) return null;
  return int.parse(match[1]!) * 60 + int.parse(match[2]!);
}

RestrictionLevel? _level(String? restrictedAt) => switch (restrictedAt) {
  null => null,
  'contract' => RestrictionLevel.contract,
  'unit' => RestrictionLevel.unit,
  'membership' => RestrictionLevel.membership,
  _ => RestrictionLevel.unknown,
};

OpeningService? _service(String service) => switch (service) {
  'ble_open' => OpeningService.bluetooth,
  'remote_open' => OpeningService.internet,
  _ => null,
};
