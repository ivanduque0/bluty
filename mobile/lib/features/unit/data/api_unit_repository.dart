import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/add_member_dto.dart';
import 'package:bluty/api/generated/models/add_member_dto_role.dart';
import 'package:bluty/api/generated/models/member_response_dto.dart';
import 'package:bluty/api/generated/models/member_response_dto_role.dart';
import 'package:bluty/api/generated/models/member_response_dto_schedule_mode.dart';
import 'package:bluty/api/generated/models/member_response_dto_suspended_by.dart';
import 'package:bluty/api/generated/models/schedule_window_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/phone_lookup.dart';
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
