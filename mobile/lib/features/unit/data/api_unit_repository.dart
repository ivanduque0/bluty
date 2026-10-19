import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/member_response_dto.dart';
import 'package:bluty/api/generated/models/member_response_dto_role.dart';
import 'package:bluty/api/generated/models/member_response_dto_schedule_mode.dart';
import 'package:bluty/api/generated/models/member_response_dto_suspended_by.dart';
import 'package:bluty/api/generated/models/schedule_window_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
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
