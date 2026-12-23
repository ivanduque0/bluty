import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/access_event_dto.dart';
import 'package:bluty/api/generated/models/access_event_dto_channel.dart';
import 'package:bluty/api/generated/models/access_event_dto_direction.dart';
import 'package:bluty/api/generated/models/access_event_dto_result.dart';
import 'package:bluty/api/generated/models/add_member_dto.dart';
import 'package:bluty/api/generated/models/add_member_dto_role.dart';
import 'package:bluty/api/generated/models/direction.dart' as api;
import 'package:bluty/api/generated/models/gate_restriction_dto_created_by_type.dart';
import 'package:bluty/api/generated/models/member_response_dto.dart';
import 'package:bluty/api/generated/models/member_response_dto_role.dart';
import 'package:bluty/api/generated/models/member_response_dto_schedule_mode.dart';
import 'package:bluty/api/generated/models/member_response_dto_suspended_by.dart';
import 'package:bluty/api/generated/models/result.dart' as api;
import 'package:bluty/api/generated/models/schedule_window_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/api/generated/models/service.dart';
import 'package:bluty/api/generated/models/service_restriction_dto_created_by_type.dart';
import 'package:bluty/api/generated/models/service_restriction_dto_service.dart';
import 'package:bluty/api/generated/models/update_member_dto.dart';
import 'package:bluty/api/generated/models/update_member_dto_role.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/phone_lookup.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// [UnitRepository] over the app's members API.
@LazySingleton(as: UnitRepository)
class ApiUnitRepository implements UnitRepository {
  ApiUnitRepository(this._api);

  final BlutyApi _api;

  @override
  Future<Result<List<UnitMember>, UnitFailure>> members({
    required String contractId,
    required String unitId,
  }) async {
    try {
      final members = await _api.appUnitMembers.appMembersList(
        contractId: contractId,
        unitId: unitId,
      );
      return Result.ok([for (final member in members) member.toDomain()]);
    } on DioException catch (error) {
      return Result.failure(_failure(error));
    }
  }

  @override
  Future<Result<PhoneLookup, AddMemberFailure>> lookUp({
    required String contractId,
    required String unitId,
    required String phone,
  }) async {
    try {
      final lookup = await _api.appUnitMembers.appMembersLookup(
        contractId: contractId,
        unitId: unitId,
        phone: phone,
      );
      final name = lookup.existingUserName;
      return Result.ok(
        PhoneLookup(
          phone: lookup.phone,
          existingName: name == null || name.isEmpty ? null : name,
          alreadyInUnit: lookup.alreadyInUnit,
        ),
      );
    } on DioException catch (error) {
      return Result.failure(_addFailure(error));
    }
  }

  @override
  Future<Result<void, AddMemberFailure>> addMember({
    required String contractId,
    required String unitId,
    required String phone,
    required MemberRole role,
    required List<WeeklyWindow> schedule,
    String? fullName,
  }) async {
    try {
      await _api.appUnitMembers.appMembersAdd(
        contractId: contractId,
        unitId: unitId,
        body: AddMemberDto(
          role: role == MemberRole.employee
              ? AddMemberDtoRole.employee
              : AddMemberDtoRole.secondary,
          phone: phone,
          fullName: fullName,
          schedule: [for (final window in schedule) window.toDto()],
        ),
      );
      return const Result.ok(null);
    } on DioException catch (error) {
      return Result.failure(_addFailure(error));
    }
  }

  @override
  Future<Result<UnitMember, EditMemberFailure>> updateMember({
    required String contractId,
    required String unitId,
    required String membershipId,
    MemberRole? role,
    List<WeeklyWindow>? schedule,
  }) async {
    final members = _api.appUnitMembers;
    try {
      // Both always go (the API reads a missing schedule as "at any time"),
      // so what isn't changing is read fresh: not what the screen showed,
      // which someone may have changed since.
      final current = (await members.appMembersList(
        contractId: contractId,
        unitId: unitId,
      )).where((m) => m.id == membershipId).firstOrNull?.toDomain();
      if (current == null) {
        return const Result.failure(EditMemberFailure.notFound);
      }
      final windows =
          schedule ?? (current.scheduled ? current.schedule : const []);
      final updated = await members.appMembersUpdate(
        contractId: contractId,
        unitId: unitId,
        membershipId: membershipId,
        body: UpdateMemberDto(
          role: switch (role ?? current.role) {
            MemberRole.employee => UpdateMemberDtoRole.employee,
            MemberRole.primary => UpdateMemberDtoRole.primary,
            MemberRole.secondary ||
            MemberRole.unknown => UpdateMemberDtoRole.secondary,
          },
          schedule: [for (final window in windows) window.toDto()],
        ),
      );
      return Result.ok(updated.toDomain());
    } on DioException catch (error) {
      return Result.failure(_editFailure(error));
    }
  }

  @override
  Future<Result<UnitMember, EditMemberFailure>> setSuspended({
    required String contractId,
    required String unitId,
    required String membershipId,
    required bool suspended,
  }) => _edit(() async {
    final members = _api.appUnitMembers;
    final updated = suspended
        ? await members.appMembersSuspend(
            contractId: contractId,
            unitId: unitId,
            membershipId: membershipId,
          )
        : await members.appMembersReactivate(
            contractId: contractId,
            unitId: unitId,
            membershipId: membershipId,
          );
    return updated.toDomain();
  });

  @override
  Future<Result<void, EditMemberFailure>> removeMember({
    required String contractId,
    required String unitId,
    required String membershipId,
  }) => _edit(
    () => _api.appUnitMembers.appMembersRemove(
      contractId: contractId,
      unitId: unitId,
      membershipId: membershipId,
    ),
  );

  @override
  Future<Result<MemberRestrictions, EditMemberFailure>> restrictions({
    required String contractId,
    required String unitId,
    required String membershipId,
  }) => _edit(() async {
    final restrictions = await _api.appMemberRestrictions
        .appMemberRestrictionsList(
          contractId: contractId,
          unitId: unitId,
          membershipId: membershipId,
        );
    return MemberRestrictions(
      gates: {
        for (final gate in restrictions.gates)
          gate.gateId:
              gate.createdByType == GateRestrictionDtoCreatedByType.cmsUser
              ? RestrictedBy.administration
              : RestrictedBy.primary,
      },
      services: {
        // A service this version doesn't know is left out.
        for (final restriction in restrictions.services)
          ?switch (restriction.service) {
            ServiceRestrictionDtoService.bleOpen => OpeningService.bluetooth,
            ServiceRestrictionDtoService.remoteOpen => OpeningService.internet,
            ServiceRestrictionDtoService.$unknown => null,
          }: restriction.createdByType ==
                  ServiceRestrictionDtoCreatedByType.cmsUser
              ? RestrictedBy.administration
              : RestrictedBy.primary,
      },
    );
  });

  @override
  Future<Result<void, EditMemberFailure>> setGateAllowed({
    required String contractId,
    required String unitId,
    required String membershipId,
    required String gateId,
    required bool allowed,
  }) {
    final restrictions = _api.appMemberRestrictions;
    return allowed
        ? _lift(
            () => restrictions.appMemberRestrictionsLiftGate(
              contractId: contractId,
              unitId: unitId,
              membershipId: membershipId,
              gateId: gateId,
            ),
          )
        : _edit(
            () => restrictions.appMemberRestrictionsRestrictGateFor(
              contractId: contractId,
              unitId: unitId,
              membershipId: membershipId,
              gateId: gateId,
            ),
          );
  }

  @override
  Future<Result<void, EditMemberFailure>> setServiceAllowed({
    required String contractId,
    required String unitId,
    required String membershipId,
    required OpeningService service,
    required bool allowed,
  }) {
    final restrictions = _api.appMemberRestrictions;
    final api = switch (service) {
      OpeningService.bluetooth => Service.bleOpen,
      OpeningService.internet => Service.remoteOpen,
    };
    return allowed
        ? _lift(
            () => restrictions.appMemberRestrictionsLiftService(
              contractId: contractId,
              unitId: unitId,
              membershipId: membershipId,
              service: api,
            ),
          )
        : _edit(
            () => restrictions.appMemberRestrictionsRestrictServiceFor(
              contractId: contractId,
              unitId: unitId,
              membershipId: membershipId,
              service: api,
            ),
          );
  }

  @override
  Future<Result<AccessPage, UnitFailure>> accesses({
    required String contractId,
    required String unitId,
    AccessFilters filters = const AccessFilters(),
    String? cursor,
  }) async {
    final search = filters.search.trim();
    try {
      final page = await _api.appAccessEvents.appUnitEventsList(
        contractId: contractId,
        unitId: unitId,
        result: switch (filters.result) {
          AccessResult.granted => api.Result.granted,
          AccessResult.denied => api.Result.denied,
          AccessResult.failed => api.Result.failed,
          AccessResult.unknown || null => null,
        },
        direction: switch (filters.direction) {
          AccessDirection.entry => api.Direction.entry,
          AccessDirection.exit => api.Direction.exit,
          null => null,
        },
        cursor: cursor,
        limit: _accessPageSize,
        gateId: filters.gateId,
        // Whole days on the phone's clock; `to` is exclusive: the day after.
        // In UTC: the client sends them without an offset, and the backend
        // would read a local time as its own.
        from: switch (filters.fromDay) {
          final day? => DateTime(day.year, day.month, day.day).toUtc(),
          null => null,
        },
        to: switch (filters.toDay) {
          final day? => DateTime(day.year, day.month, day.day + 1).toUtc(),
          null => null,
        },
        // The backend takes 2 to 60 characters.
        search: search.length >= 2
            ? search.substring(0, search.length.clamp(0, 60))
            : null,
      );
      return Result.ok(
        AccessPage(
          items: [for (final event in page.items) event.toDomain()],
          nextCursor: page.nextCursor,
        ),
      );
    } on DioException catch (error) {
      return Result.failure(_failure(error));
    }
  }

  static const _accessPageSize = 30;

  static Future<Result<T, EditMemberFailure>> _edit<T>(
    Future<T> Function() call,
  ) async {
    try {
      return Result.ok(await call());
    } on DioException catch (error) {
      return Result.failure(_editFailure(error));
    }
  }

  /// Lifting a restriction that's already gone is done. Any other 404 (the
  /// member, unit or contract gone) is not.
  static Future<Result<void, EditMemberFailure>> _lift(
    Future<void> Function() call,
  ) async {
    try {
      await call();
      return const Result.ok(null);
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['code'] == 'RESTRICTION_NOT_FOUND') {
        return const Result.ok(null);
      }
      return Result.failure(_editFailure(error));
    }
  }

  static EditMemberFailure _editFailure(DioException error) {
    if (error.isOffline) return EditMemberFailure.offline;
    final body = error.response?.data;
    final code = body is Map ? body['code'] : null;
    return switch ((error.response?.statusCode, code)) {
      (409, 'MEMBER_LIMIT_EXCEEDED') => EditMemberFailure.limitReached,
      (409, 'MEMBERSHIP_ALREADY_SUSPENDED' || 'MEMBERSHIP_NOT_SUSPENDED') =>
        EditMemberFailure.outOfDate,
      (400, 'INVALID_SCHEDULE') => EditMemberFailure.invalidSchedule,
      (403, 'SET_BY_ADMINISTRATION') => EditMemberFailure.setByAdministration,
      (403, 'MEMBER_NOT_MANAGEABLE') => EditMemberFailure.notManageable,
      (403, _) => EditMemberFailure.notAllowed,
      (404, _) => EditMemberFailure.notFound,
      _ => EditMemberFailure.unknown,
    };
  }

  static AddMemberFailure _addFailure(DioException error) {
    if (error.isOffline) return AddMemberFailure.offline;
    final body = error.response?.data;
    final code = body is Map ? body['code'] : null;
    return switch ((error.response?.statusCode, code)) {
      (409, 'MEMBER_LIMIT_EXCEEDED') => AddMemberFailure.limitReached,
      (409, 'MEMBER_ALREADY_IN_UNIT') => AddMemberFailure.alreadyInUnit,
      (400, 'INVALID_PHONE') => AddMemberFailure.invalidPhone,
      (400, 'FULL_NAME_REQUIRED') => AddMemberFailure.fullNameRequired,
      (400, 'INVALID_SCHEDULE') => AddMemberFailure.invalidSchedule,
      (429, _) => AddMemberFailure.tooManyLookups,
      (403, _) => AddMemberFailure.notAllowed,
      _ => AddMemberFailure.unknown,
    };
  }

  static UnitFailure _failure(DioException error) => switch (error) {
    _ when error.isOffline => UnitFailure.offline,
    // NOT_PRIMARY_OF_UNIT: suspended, demoted or removed since.
    _ when error.response?.statusCode == 403 => UnitFailure.notAllowed,
    _ => UnitFailure.unknown,
  };
}

/// The API's DTOs stop here: nothing past `data` sees them.
extension on MemberResponseDto {
  UnitMember toDomain() => UnitMember(
    membershipId: id,
    userId: user.id,
    fullName: user.fullName,
    phone: user.phone,
    role: switch (role) {
      MemberResponseDtoRole.primary => MemberRole.primary,
      MemberResponseDtoRole.secondary => MemberRole.secondary,
      MemberResponseDtoRole.employee => MemberRole.employee,
      MemberResponseDtoRole.$unknown => MemberRole.unknown,
    },
    scheduled: scheduleMode == MemberResponseDtoScheduleMode.scheduled,
    schedule: [for (final window in schedule) ?window.toDomain()],
    suspended: suspended,
    suspendedByAdministration:
        suspendedBy == MemberResponseDtoSuspendedBy.cmsUser,
  );
}

extension on AccessEventDto {
  UnitAccess toDomain() => UnitAccess(
    id: id,
    personName: snapshot.userFullName,
    phone: snapshot.userPhone,
    gateName: snapshot.gateName,
    direction: switch (direction) {
      AccessEventDtoDirection.entry => AccessDirection.entry,
      AccessEventDtoDirection.exit => AccessDirection.exit,
      AccessEventDtoDirection.$unknown || null => null,
    },
    channel: switch (channel) {
      AccessEventDtoChannel.ble => AccessChannel.bluetooth,
      AccessEventDtoChannel.remote => AccessChannel.internet,
      AccessEventDtoChannel.$unknown => AccessChannel.unknown,
    },
    result: switch (result) {
      AccessEventDtoResult.granted => AccessResult.granted,
      AccessEventDtoResult.denied => AccessResult.denied,
      AccessEventDtoResult.failed => AccessResult.failed,
      AccessEventDtoResult.$unknown => AccessResult.unknown,
    },
    reason: switch (reason) {
      'gate_not_in_contract' => AccessReason.gateNotInContract,
      'membership_deleted' => AccessReason.membershipDeleted,
      'membership_suspended' => AccessReason.membershipSuspended,
      'membership_not_yet_valid' => AccessReason.membershipNotYetValid,
      'membership_expired' => AccessReason.membershipExpired,
      'invalid_channel' => AccessReason.invalidChannel,
      'service_restricted' => AccessReason.serviceRestricted,
      'gate_restricted' => AccessReason.gateRestricted,
      'invalid_role' => AccessReason.invalidRole,
      'invalid_schedule_mode' => AccessReason.invalidScheduleMode,
      'outside_schedule' => AccessReason.outsideSchedule,
      'sync_expired' => AccessReason.syncExpired,
      'ble_connection_failed' => AccessReason.bluetoothFailed,
      'controller_rejected' => AccessReason.controllerRejected,
      'timeout' => AccessReason.timeout,
      'unknown_time_zone' => AccessReason.unknownTimeZone,
      'not_in_synced_data' => AccessReason.notInSyncedData,
      'missing_key' => AccessReason.missingKey,
      'invalid_key' => AccessReason.invalidKey,
      'actuator_unreachable' => AccessReason.actuatorUnreachable,
      'actuator_rejected' => AccessReason.actuatorRejected,
      _ => null,
    },
    occurredAt: occurredAt,
  );
}

extension on WeeklyWindow {
  ScheduleWindowDto toDto() => ScheduleWindowDto(
    dayOfWeek: switch (day) {
      Weekday.monday => ScheduleWindowDtoDayOfWeek.monday,
      Weekday.tuesday => ScheduleWindowDtoDayOfWeek.tuesday,
      Weekday.wednesday => ScheduleWindowDtoDayOfWeek.wednesday,
      Weekday.thursday => ScheduleWindowDtoDayOfWeek.thursday,
      Weekday.friday => ScheduleWindowDtoDayOfWeek.friday,
      Weekday.saturday => ScheduleWindowDtoDayOfWeek.saturday,
      Weekday.sunday => ScheduleWindowDtoDayOfWeek.sunday,
    },
    start: start,
    end: end,
  );
}

extension on ScheduleWindowDto {
  /// Null for a day this version doesn't know.
  WeeklyWindow? toDomain() {
    final day = switch (dayOfWeek) {
      ScheduleWindowDtoDayOfWeek.monday => Weekday.monday,
      ScheduleWindowDtoDayOfWeek.tuesday => Weekday.tuesday,
      ScheduleWindowDtoDayOfWeek.wednesday => Weekday.wednesday,
      ScheduleWindowDtoDayOfWeek.thursday => Weekday.thursday,
      ScheduleWindowDtoDayOfWeek.friday => Weekday.friday,
      ScheduleWindowDtoDayOfWeek.saturday => Weekday.saturday,
      ScheduleWindowDtoDayOfWeek.sunday => Weekday.sunday,
      ScheduleWindowDtoDayOfWeek.$unknown => null,
    };
    return day == null ? null : WeeklyWindow(day: day, start: start, end: end);
  }
}
