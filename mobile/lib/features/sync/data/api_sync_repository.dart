import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/app_profile_dto.dart';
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
import 'package:talker_flutter/talker_flutter.dart';

/// `GET /app/sync` into the local database, and the secrets into secure
/// storage.
@LazySingleton(as: SyncRepository)
class ApiSyncRepository implements SyncRepository {
  ApiSyncRepository(
    this._api,
    this._device,
    this._db,
    this._secrets,
    this._talker,
  );

  final BlutyApi _api;
  final DeviceIdentity _device;
  final AppDatabase _db;
  final ControllerSecretStore _secrets;
  final Talker _talker;

  /// Syncs and clears run one after the other, in the order they're asked.
  Future<void> _queue = Future.value();
  Future<Result<void, SyncFailure>>? _running;

  @override
  Future<Result<void, SyncFailure>> sync() {
    if (_running case final running?) return running;
    late final Future<Result<void, SyncFailure>> started;
    started = _serially(_sync).whenComplete(() {
      // Unless a wipe already let a newer one start.
      if (identical(_running, started)) _running = null;
    });
    return _running = started;
  }

  @override
  Future<void> clear() {
    // A sync asked from now on is for the next session: it must run after
    // the wipe, not join the one the wipe is waiting for.
    _running = null;
    return _serially(() async {
      await _db.clear();
      await _secrets.clear();
    });
  }

  Future<T> _serially<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<Result<void, SyncFailure>> _sync() async {
    final SyncResponseDto response;
    try {
      response = await _api.appSync.appSyncSync(
        xDeviceIdentifier: await _device.identifier,
      );
    } on DioException catch (error) {
      return _failed(switch (error) {
        _ when error.isOffline => SyncFailure.offline,
        _ when _isDeviceMismatch(error) => SyncFailure.deviceMismatch,
        _ => SyncFailure.unknown,
      }, error);
      // An answer it can't read: syncing again is the only way out.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      return _failed(SyncFailure.unknown, error);
    }
    final user = await _currentUser();
    try {
      await _store(response, user);
      return const Result.ok(null);
      // Rolled back: the previous sync is still there.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      return _failed(SyncFailure.unknown, error);
    }
  }

  /// Who is logged in isn't in the sync, and Inicio needs it offline too. If it
  /// can't be read, null: the sync is stored anyway (its permissions and
  /// validity matter more) and the person from before stays.
  Future<AppProfileDto?> _currentUser() async {
    try {
      return await _api.appAuth.appAuthMe();
      // Any failure (network, unreadable answer) only skips the refresh.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      _talker.warning('Profile not refreshed (${error.runtimeType})');
      return null;
    }
  }

  /// Only the error's type: its text may quote the answer, secrets included.
  Result<void, SyncFailure> _failed(SyncFailure failure, Object error) {
    final status = error is DioException
        ? ' ${error.response?.statusCode}'
        : '';
    _talker.warning(
      'Sync failed: ${failure.name} (${error.runtimeType}$status)',
    );
    return Result.failure(failure);
  }

  /// Any other conflict the API may add must not sign the person out.
  static bool _isDeviceMismatch(DioException error) {
    final body = error.response?.data;
    return error.response?.statusCode == 409 &&
        body is Map &&
        body['code'] == 'DEVICE_MISMATCH';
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
  Future<void> _store(SyncResponseDto response, AppProfileDto? me) =>
      _db.transaction(() async {
        final previousUser = me == null
            ? await _db.select(_db.users).getSingleOrNull()
            : null;
        await _db.deleteSyncedData();
        await _db.batch((batch) {
          if (me != null) {
            batch.insert(
              _db.users,
              UsersCompanion.insert(
                id: me.user.id,
                fullName: me.user.fullName,
                phone: me.user.phone,
                deviceName: Value(me.device.name),
                deviceBoundAt: Value(me.device.boundAt),
              ),
            );
          } else if (previousUser != null) {
            batch.insert(_db.users, previousUser);
          }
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
                  name: Value(controller.name),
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
          maxPrimaryPerUnit: Value(
            membership.contract.maxPrimaryPerUnit.toInt(),
          ),
          maxSecondaryPerUnit: Value(
            membership.contract.maxSecondaryPerUnit.toInt(),
          ),
          maxEmployeePerUnit: Value(
            membership.contract.maxEmployeePerUnit.toInt(),
          ),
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
            type: Value(gate.type.json),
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
