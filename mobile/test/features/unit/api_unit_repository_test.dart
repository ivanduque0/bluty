import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_unit_members_client.dart';
import 'package:bluty/api/generated/models/member_response_dto.dart';
import 'package:bluty/api/generated/models/member_response_dto_role.dart';
import 'package:bluty/api/generated/models/member_response_dto_schedule_mode.dart';
import 'package:bluty/api/generated/models/member_response_dto_suspended_by.dart';
import 'package:bluty/api/generated/models/member_user_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/data/api_unit_repository.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockMembersClient extends Mock implements AppUnitMembersClient;

MemberResponseDto _member({
  String id = 'm2',
  MemberResponseDtoRole role = MemberResponseDtoRole.employee,
  List<ScheduleWindowDto> schedule = const [],
  bool suspended = false,
  MemberResponseDtoSuspendedBy? suspendedBy,
}) => MemberResponseDto(
  role: role,
  scheduleMode: schedule.isEmpty
      ? MemberResponseDtoScheduleMode.always
      : MemberResponseDtoScheduleMode.scheduled,
  schedule: schedule,
  suspendedBy: suspendedBy,
  id: id,
  unitId: 'un1',
  suspended: suspended,
  suspendedAt: suspended ? DateTime.utc(2026, 10, 10) : null,
  createdAt: DateTime.utc(2026, 10),
  user: const MemberUserDto(
    id: 'u2',
    fullName: 'Luisa Rojas',
    phone: '+584243001122',
    email: null,
  ),
);

DioException _status(int code) => DioException.badResponse(
  statusCode: code,
  requestOptions: RequestOptions(),
  response: Response(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late _MockMembersClient client;
  late ApiUnitRepository repository;

  setUp(() {
    client = _MockMembersClient();
    final api = _MockApi();
    when(() => api.appUnitMembers).thenReturn(client);
    repository = ApiUnitRepository(api);
  });

  void respond(List<MemberResponseDto> members) =>
      when(() => client.appMembersList(contractId: 'c1', unitId: 'un1'))
          .thenAnswer((_) async => members);

  void fail(Object error) =>
      when(() => client.appMembersList(contractId: 'c1', unitId: 'un1'))
          .thenThrow(error);

  test("reads the unit's members, with their schedules", () async {
    respond([
      _member(
        schedule: const [
          ScheduleWindowDto(
            dayOfWeek: ScheduleWindowDtoDayOfWeek.monday,
            start: '08:00',
            end: '14:00',
          ),
        ],
      ),
    ]);

    final result = await repository.members(contractId: 'c1', unitId: 'un1');

    expect(
      result,
      const Result<List<UnitMember>, UnitFailure>.ok([
        UnitMember(
          membershipId: 'm2',
          userId: 'u2',
          fullName: 'Luisa Rojas',
          phone: '+584243001122',
          role: MemberRole.employee,
          scheduled: true,
          schedule: [
            WeeklyWindow(day: Weekday.monday, start: '08:00', end: '14:00'),
          ],
          suspended: false,
          suspendedByAdministration: false,
        ),
      ]),
    );
  });

  test('tells who suspended a member', () async {
    respond([
      _member(
        suspended: true,
        suspendedBy: MemberResponseDtoSuspendedBy.cmsUser,
      ),
      _member(
        id: 'm3',
        suspended: true,
        suspendedBy: MemberResponseDtoSuspendedBy.member,
      ),
    ]);

    final members = (await repository.members(
      contractId: 'c1',
      unitId: 'un1',
    ) as Ok<List<UnitMember>, UnitFailure>).value;

    expect(
      [for (final m in members) m.suspendedByAdministration],
      [true, false],
    );
  });

  test(
    'values newer than the app: an unknown role, a day it cannot use',
    () async {
      respond([
        _member(
          role: MemberResponseDtoRole.$unknown,
          schedule: const [
            ScheduleWindowDto(
              dayOfWeek: ScheduleWindowDtoDayOfWeek.$unknown,
              start: '08:00',
              end: '14:00',
            ),
          ],
        ),
      ]);

      final member = (await repository.members(
        contractId: 'c1',
        unitId: 'un1',
      ) as Ok<List<UnitMember>, UnitFailure>).value.single;

      expect(member.role, MemberRole.unknown);
      expect(member.schedule, isEmpty);
    },
  );

  test('says when there is no network', () async {
    fail(
      DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'offline',
      ),
    );

    expect(
      await repository.members(contractId: 'c1', unitId: 'un1'),
      const Result<List<UnitMember>, UnitFailure>.failure(UnitFailure.offline),
    );
  });

  test('says when the person is no longer a primary of the unit', () async {
    fail(_status(403));

    expect(
      await repository.members(contractId: 'c1', unitId: 'un1'),
      const Result<List<UnitMember>, UnitFailure>.failure(
        UnitFailure.notAllowed,
      ),
    );
  });

  test('anything else is unknown', () async {
    fail(_status(500));

    expect(
      await repository.members(contractId: 'c1', unitId: 'un1'),
      const Result<List<UnitMember>, UnitFailure>.failure(UnitFailure.unknown),
    );
  });
}
