import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/api/generated/models/service_access_dto_service.dart';
import 'package:bluty/api/generated/models/sync_membership_dto.dart';
import 'package:bluty/api/generated/models/sync_response_dto.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:bluty/features/sync/domain/sync_failure.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

/// `GET /app/sync` into the local database, and the secrets into secure
/// storage.
@LazySingleton(as: SyncRepository)
class ApiSyncRepository implements SyncRepository {
  ApiSyncRepository(this._api, this._device, this._db, this._secrets);

  final BlutyApi _api;
  final DeviceIdentity _device;
  final AppDatabase _db;
  final ControllerSecretStore _secrets;

  @override
  Future<Result<void, SyncFailure>> sync() async {
    final SyncResponseDto response;
    try {
      response = await _api.appSync.appSyncSync(
        xDeviceIdentifier: await _device.identifier,
      );
    } on DioException catch (error) {
      return Result.failure(switch (error) {
        _ when error.isOffline => SyncFailure.offline,
        _ when error.response?.statusCode == 409 => SyncFailure.deviceMismatch,
        _ => SyncFailure.unknown,
      });
      // An answer it can't read: syncing again is the only way out.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return const Result.failure(SyncFailure.unknown);
    }
    try {
      await _store(response);
      return const Result.ok(null);
      // Rolled back: the previous sync is still there.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return const Result.failure(SyncFailure.unknown);
    }
  }

  @override
  Future<SyncValidity?> validity() async {
    final state = await _db.syncState();
    if (state == null) return null;
    return SyncValidity(
      syncedAt: state.syncedAt,
      validityDays: state.validityDays,
    );
  }

  /// All or nothing: the secrets go last, inside the transaction, so the sync
  /// is recorded only if they were saved too.
  Future<void> _store(SyncResponseDto response) => _db.transaction(() async {
    await _db.clear();
    await _db.batch((batch) {
      for (final (position, membership) in response.memberships.indexed) {
        _insertMembership(batch, membership, position);
      }
      for (final controller in response.controllers) {
        batch
          ..insert(
            _db.controllers,
            ControllersCompanion.insert(
              id: controller.id,
              contractId: controller.contractId,
              bleName: controller.bleName,
            ),
          )
          ..insertAll(_db.controllerGates, [
            for (final gateId in controller.gateIds)
              ControllerGatesCompanion.insert(
                controllerId: controller.id,
                gateId: gateId,
              ),
          ]);
      }
    });
    await _db.saveSyncState(
      syncedAt: response.syncedAt,
      validityDays: response.validityDays.toInt(),
    );
    await _secrets.replaceAll({
      for (final controller in response.controllers)
        controller.id: controller.secret,
    });
  });

  void _insertMembership(
    Batch batch,
    SyncMembershipDto membership,
    int position,
  ) {
    final id = membership.id;
    batch
      ..insert(
        _db.memberships,
        MembershipsCompanion.insert(
          id: id,
          role: membership.role.json ?? _unknown,
          suspended: membership.suspended,
          scheduleMode: membership.scheduleMode.json ?? _unknown,
          unitId: membership.unit.id,
          unitLabel: membership.unit.label,
          contractId: membership.contract.id,
          contractName: membership.contract.name,
          contractTimezone: membership.contract.timezone,
          position: position,
        ),
      )
      // A window on a day or a service this app doesn't know can't be used:
      // dropping it only ever means less access.
      ..insertAll(_db.scheduleWindows, [
        for (final window in membership.schedule)
          if (window.dayOfWeek != ScheduleWindowDtoDayOfWeek.$unknown)
            ScheduleWindowsCompanion.insert(
              membershipId: id,
              dayOfWeek: window.dayOfWeek.json!,
              startTime: window.start,
              endTime: window.end,
            ),
      ])
      ..insertAll(_db.gateAccesses, [
        for (final gate in membership.access.gates)
          GateAccessesCompanion.insert(
            membershipId: id,
            gateId: gate.gateId,
            name: gate.name,
            allowed: gate.allowed,
            restrictedAt: Value(
              gate.restrictedAt == null
                  ? null
                  : gate.restrictedAt!.json ?? _unknown,
            ),
          ),
      ])
      ..insertAll(_db.serviceAccesses, [
        for (final service in membership.access.services)
          if (service.service != ServiceAccessDtoService.$unknown)
            ServiceAccessesCompanion.insert(
              membershipId: id,
              service: service.service.json!,
              allowed: service.allowed,
              restrictedAt: Value(
                service.restrictedAt == null
                    ? null
                    : service.restrictedAt!.json ?? _unknown,
              ),
            ),
      ]);
  }

  /// What the generated client leaves of a value newer than the app: it
  /// doesn't keep the API's text.
  static const _unknown = 'unknown';
}
