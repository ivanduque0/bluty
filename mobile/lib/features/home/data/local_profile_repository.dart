import 'package:bluty/api/generated/models/sync_membership_dto_role.dart';
import 'package:bluty/core/database/app_database.dart' hide Membership;
import 'package:bluty/core/database/app_database.dart' as stored;
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

/// The profile from the local database, written there by the sync: Inicio
/// works without internet.
@LazySingleton(as: ProfileRepository)
class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._db);

  final AppDatabase _db;

  static const _activeMembershipKey = 'active_membership_id';

  /// The query only signals: drift re-runs a watched query whenever a table in
  /// `readsFrom` changes, and each time `_read` reads the whole profile.
  /// `readsFrom` must list every table `_read` reads, or the profile stops
  /// following it.
  @override
  Stream<Profile?> watchProfile() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.users,
          _db.memberships,
          _db.gateAccesses,
          _db.serviceAccesses,
          _db.syncStates,
          _db.preferences,
        },
      )
      .watch()
      .asyncMap((_) => _read());

  @override
  Future<void> setActiveMembership(String membershipId) =>
      _db.setPreference(_activeMembershipKey, membershipId);

  /// In one transaction: never half of a sync.
  Future<Profile?> _read() => _db.transaction(() async {
    final user = await _db.select(_db.users).getSingleOrNull();
    final state = await _db.syncState();
    if (user == null || state == null) return null;
    final memberships = await (_db.select(
      _db.memberships,
    )..orderBy([(m) => OrderingTerm(expression: m.position)])).get();
    final gates = <String, List<ContractGate>>{};
    final gateRows = await (_db.select(
      _db.gateAccesses,
    )..orderBy([(g) => OrderingTerm(expression: g.name)])).get();
    for (final row in gateRows) {
      (gates[row.membershipId] ??= []).add(
        ContractGate(
          id: row.gateId,
          name: row.name,
          restrictedForUnit: _forUnit(row.restrictedAt),
        ),
      );
    }
    final servicesForUnit = <String, Set<OpeningService>>{};
    for (final row in await _db.select(_db.serviceAccesses).get()) {
      final service = switch (row.service) {
        'ble_open' => OpeningService.bluetooth,
        'remote_open' => OpeningService.internet,
        _ => null,
      };
      if (service != null && _forUnit(row.restrictedAt)) {
        (servicesForUnit[row.membershipId] ??= {}).add(service);
      }
    }
    return Profile(
      user: ProfileUser(
        id: user.id,
        fullName: user.fullName,
        phone: user.phone,
      ),
      memberships: [
        for (final row in memberships)
          row.toDomain(
            gates: gates[row.id] ?? const [],
            servicesRestrictedForUnit: servicesForUnit[row.id] ?? const {},
          ),
      ],
      validity: SyncValidity(
        syncedAt: state.syncedAt,
        validityDays: state.validityDays,
      ),
      activeMembershipId: await _db.preference(_activeMembershipKey),
      device: switch (user.deviceBoundAt) {
        final boundAt? => BoundDevice(name: user.deviceName, boundAt: boundAt),
        null => null,
      },
    );
  });
}

/// The stored rows stop here: nothing past `data` sees them.
extension on stored.Membership {
  Membership toDomain({
    required List<ContractGate> gates,
    required Set<OpeningService> servicesRestrictedForUnit,
  }) => Membership(
    id: id,
    // Stored as the API's text (the sync writes the enum's `json`), so it is
    // read back with the same enum.
    role: switch (SyncMembershipDtoRole.fromJson(role)) {
      SyncMembershipDtoRole.primary => MemberRole.primary,
      SyncMembershipDtoRole.secondary => MemberRole.secondary,
      SyncMembershipDtoRole.employee => MemberRole.employee,
      SyncMembershipDtoRole.$unknown => MemberRole.unknown,
    },
    suspended: suspended,
    unitId: unitId,
    unitLabel: unitLabel,
    contractId: contractId,
    contractName: contractName,
    contractTimezone: contractTimezone,
    limits: switch ((
      maxPrimaryPerUnit,
      maxSecondaryPerUnit,
      maxEmployeePerUnit,
    )) {
      (final primary?, final secondary?, final employee?) => MemberLimits(
        primary: primary,
        secondary: secondary,
        employee: employee,
      ),
      _ => null,
    },
    gates: gates,
    servicesRestrictedForUnit: servicesRestrictedForUnit,
  );
}

/// The widest level restricting it is the unit or the contract: only the
/// administration sets those. A level this version doesn't know counts too,
/// so it's never shown as changeable.
bool _forUnit(String? restrictedAt) =>
    restrictedAt != null && restrictedAt != 'membership';
