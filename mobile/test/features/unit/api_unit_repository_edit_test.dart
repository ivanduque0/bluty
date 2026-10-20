import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_member_restrictions_client.dart';
import 'package:bluty/api/generated/clients/app_unit_members_client.dart';
import 'package:bluty/api/generated/models/gate_restriction_dto.dart';
import 'package:bluty/api/generated/models/gate_restriction_dto_created_by_type.dart';
import 'package:bluty/api/generated/models/member_response_dto.dart';
import 'package:bluty/api/generated/models/member_response_dto_role.dart';
import 'package:bluty/api/generated/models/member_response_dto_schedule_mode.dart';
import 'package:bluty/api/generated/models/member_response_dto_suspended_by.dart';
import 'package:bluty/api/generated/models/member_user_dto.dart';
import 'package:bluty/api/generated/models/restrictions_at_level_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/api/generated/models/service.dart';
import 'package:bluty/api/generated/models/service_restriction_dto.dart';
import 'package:bluty/api/generated/models/service_restriction_dto_created_by_type.dart';
import 'package:bluty/api/generated/models/service_restriction_dto_service.dart';
import 'package:bluty/api/generated/models/update_member_dto.dart';
import 'package:bluty/api/generated/models/update_member_dto_role.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/data/api_unit_repository.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockMembersClient extends Mock implements AppUnitMembersClient;

class _MockRestrictionsClient extends Mock
    implements AppMemberRestrictionsClient;

MemberResponseDto _dto({
  MemberResponseDtoRole role = MemberResponseDtoRole.employee,
  bool suspended = false,
  List<ScheduleWindowDto> windows = const [
    ScheduleWindowDto(
      dayOfWeek: ScheduleWindowDtoDayOfWeek.saturday,
      start: '09:00',
      end: '12:00',
    ),
  ],
}) => MemberResponseDto(
  role: role,
  scheduleMode: MemberResponseDtoScheduleMode.scheduled,
  schedule: windows,
  suspendedBy: suspended ? MemberResponseDtoSuspendedBy.member : null,
  id: 'm3',
  unitId: 'un1',
  suspended: suspended,
  suspendedAt: null,
  createdAt: DateTime.utc(2026, 10),
  user: const MemberUserDto(
    id: 'u3',
    fullName: 'Luisa Rojas',
    phone: '+584243001122',
    email: null,
  ),
);

DioException _status(int code, {String? errorCode}) => DioException.badResponse(
  statusCode: code,
  requestOptions: RequestOptions(),
  response: Response(
    requestOptions: RequestOptions(),
    statusCode: code,
    data: errorCode == null
        ? null
        : {'statusCode': code, 'code': errorCode, 'message': 'x'},
  ),
);

void main() {
  late _MockMembersClient members;
  late _MockRestrictionsClient restrictions;
  late ApiUnitRepository repository;

  setUpAll(() {
    registerFallbackValue(const UpdateMemberDto());
    registerFallbackValue(Service.remoteOpen);
  });

  setUp(() {
    members = _MockMembersClient();
    restrictions = _MockRestrictionsClient();
    final api = _MockApi();
    when(() => api.appUnitMembers).thenReturn(members);
    when(() => api.appMemberRestrictions).thenReturn(restrictions);
    repository = ApiUnitRepository(api);
  });

  group('editing', () {
    // What the backend has now: Sunday, though the screen still showed
    // Saturday (someone changed it meanwhile).
    const sunday = ScheduleWindowDto(
      dayOfWeek: ScheduleWindowDtoDayOfWeek.sunday,
      start: '10:00',
      end: '13:00',
    );

    void now(List<MemberResponseDto> unit) =>
        when(() => members.appMembersList(contractId: 'c1', unitId: 'un1'))
            .thenAnswer((_) async => unit);

    void answer(MemberResponseDto dto) => when(
      () => members.appMembersUpdate(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => dto);

    test('a role change sends the schedule the backend has now, or the '
        'backend would clear it (or bring back an old one)', () async {
      now([
        _dto(windows: const [sunday]),
      ]);
      answer(_dto(role: MemberResponseDtoRole.secondary));

      final result = await repository.updateMember(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
        role: MemberRole.secondary,
      );

      verify(
        () => members.appMembersUpdate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          body: const UpdateMemberDto(
            role: UpdateMemberDtoRole.secondary,
            schedule: [sunday],
          ),
        ),
      ).called(1);
      expect(
        (result as Ok<UnitMember, EditMemberFailure>).value.role,
        MemberRole.secondary,
      );
    });

    test('a schedule change keeps the role the backend has now; no hours '
        'means at any time', () async {
      now([_dto(role: MemberResponseDtoRole.secondary)]);
      answer(_dto());

      await repository.updateMember(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
        schedule: const [],
      );

      verify(
        () => members.appMembersUpdate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          body: const UpdateMemberDto(
            role: UpdateMemberDtoRole.secondary,
            schedule: [],
          ),
        ),
      ).called(1);
    });

    test('someone no longer in the unit is not found', () async {
      now([]);

      expect(
        await repository.updateMember(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          role: MemberRole.secondary,
        ),
        const Result<UnitMember, EditMemberFailure>.failure(
          EditMemberFailure.notFound,
        ),
      );
      verifyNever(
        () => members.appMembersUpdate(
          contractId: any(named: 'contractId'),
          unitId: any(named: 'unitId'),
          membershipId: any(named: 'membershipId'),
          body: any(named: 'body'),
        ),
      );
    });

    test('without reading the unit first, nothing is sent', () async {
      when(() => members.appMembersList(contractId: 'c1', unitId: 'un1'))
          .thenThrow(_status(403, errorCode: 'NOT_PRIMARY_OF_UNIT'));

      expect(
        await repository.updateMember(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          role: MemberRole.secondary,
        ),
        const Result<UnitMember, EditMemberFailure>.failure(
          EditMemberFailure.notAllowed,
        ),
      );
    });

    test("explains the backend's refusals", () async {
      now([_dto()]);
      for (final (error, failure) in [
        (
          _status(409, errorCode: 'MEMBER_LIMIT_EXCEEDED'),
          EditMemberFailure.limitReached,
        ),
        (
          _status(400, errorCode: 'INVALID_SCHEDULE'),
          EditMemberFailure.invalidSchedule,
        ),
        (
          _status(403, errorCode: 'MEMBER_NOT_MANAGEABLE'),
          EditMemberFailure.notManageable,
        ),
        (
          _status(403, errorCode: 'NOT_PRIMARY_OF_UNIT'),
          EditMemberFailure.notAllowed,
        ),
        (
          _status(404, errorCode: 'MEMBERSHIP_NOT_FOUND'),
          EditMemberFailure.notFound,
        ),
        (_status(500), EditMemberFailure.unknown),
        (
          DioException.connectionError(
            requestOptions: RequestOptions(),
            reason: 'offline',
          ),
          EditMemberFailure.offline,
        ),
      ]) {
        when(
          () => members.appMembersUpdate(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            body: any(named: 'body'),
          ),
        ).thenThrow(error);

        expect(
          await repository.updateMember(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            role: MemberRole.secondary,
          ),
          Result<UnitMember, EditMemberFailure>.failure(failure),
          reason: '${error.response?.data}',
        );
      }
    });
  });

  group('suspending', () {
    test('suspends and reactivates, answering with the member', () async {
      when(
        () => members.appMembersSuspend(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
        ),
      ).thenAnswer((_) async => _dto(suspended: true));
      when(
        () => members.appMembersReactivate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
        ),
      ).thenAnswer((_) async => _dto());

      final suspended = await repository.setSuspended(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
        suspended: true,
      );
      final active = await repository.setSuspended(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
        suspended: false,
      );

      expect(
        (suspended as Ok<UnitMember, EditMemberFailure>).value.suspended,
        isTrue,
      );
      expect(
        (active as Ok<UnitMember, EditMemberFailure>).value.suspended,
        isFalse,
      );
    });

    test("can't undo the administration's suspension", () async {
      when(
        () => members.appMembersReactivate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
        ),
      ).thenThrow(_status(403, errorCode: 'SET_BY_ADMINISTRATION'));

      expect(
        await repository.setSuspended(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          suspended: false,
        ),
        const Result<UnitMember, EditMemberFailure>.failure(
          EditMemberFailure.setByAdministration,
        ),
      );
    });
  });

  test('removes a member', () async {
    when(
      () => members.appMembersRemove(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
      ),
    ).thenAnswer((_) async {});

    expect(
      await repository.removeMember(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
      ),
      const Result<void, EditMemberFailure>.ok(null),
    );
  });

  group('restrictions', () {
    test("reads the member's own, and who set each", () async {
      when(
        () => restrictions.appMemberRestrictionsList(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
        ),
      ).thenAnswer(
        (_) async => RestrictionsAtLevelDto(
          gates: [
            GateRestrictionDto(
              createdByType: GateRestrictionDtoCreatedByType.cmsUser,
              id: 'r1',
              gateId: 'gym',
              gateName: 'Gimnasio',
              createdById: 'admin',
              createdAt: DateTime.utc(2026, 10),
            ),
            GateRestrictionDto(
              createdByType: GateRestrictionDtoCreatedByType.member,
              id: 'r2',
              gateId: 'garage',
              gateName: 'Garaje',
              createdById: 'u1',
              createdAt: DateTime.utc(2026, 10),
            ),
          ],
          services: [
            ServiceRestrictionDto(
              service: ServiceRestrictionDtoService.remoteOpen,
              createdByType: ServiceRestrictionDtoCreatedByType.member,
              id: 'r3',
              createdById: 'u1',
              createdAt: DateTime.utc(2026, 10),
            ),
            ServiceRestrictionDto(
              service: ServiceRestrictionDtoService.bleOpen,
              createdByType: ServiceRestrictionDtoCreatedByType.cmsUser,
              id: 'r4',
              createdById: 'admin',
              createdAt: DateTime.utc(2026, 10),
            ),
          ],
        ),
      );

      expect(
        await repository.restrictions(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
        ),
        const Result<MemberRestrictions, EditMemberFailure>.ok(
          MemberRestrictions(
            gates: {
              'gym': RestrictedBy.administration,
              'garage': RestrictedBy.primary,
            },
            services: {
              OpeningService.internet: RestrictedBy.primary,
              OpeningService.bluetooth: RestrictedBy.administration,
            },
          ),
        ),
      );
    });

    test('restricts and lifts a gate', () async {
      when(
        () => restrictions.appMemberRestrictionsRestrictGateFor(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
        ),
      ).thenAnswer((_) async {});
      when(
        () => restrictions.appMemberRestrictionsLiftGate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
        ),
      ).thenAnswer((_) async {});

      expect(
        await repository.setGateAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
          allowed: false,
        ),
        const Result<void, EditMemberFailure>.ok(null),
      );
      expect(
        await repository.setGateAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
          allowed: true,
        ),
        const Result<void, EditMemberFailure>.ok(null),
      );
    });

    test('lifting one already gone is done', () async {
      when(
        () => restrictions.appMemberRestrictionsLiftService(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          service: Service.remoteOpen,
        ),
      ).thenThrow(_status(404, errorCode: 'RESTRICTION_NOT_FOUND'));

      expect(
        await repository.setServiceAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          service: OpeningService.internet,
          allowed: true,
        ),
        const Result<void, EditMemberFailure>.ok(null),
      );
    });

    test('lifting one for someone no longer in the unit is not done', () async {
      when(
        () => restrictions.appMemberRestrictionsLiftGate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
        ),
      ).thenThrow(_status(404, errorCode: 'MEMBERSHIP_NOT_FOUND'));

      expect(
        await repository.setGateAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
          allowed: true,
        ),
        const Result<void, EditMemberFailure>.failure(
          EditMemberFailure.notFound,
        ),
      );
    });

    test("can't lift one the administration set", () async {
      when(
        () => restrictions.appMemberRestrictionsLiftGate(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'gym',
        ),
      ).thenThrow(_status(403, errorCode: 'SET_BY_ADMINISTRATION'));

      expect(
        await repository.setGateAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'gym',
          allowed: true,
        ),
        const Result<void, EditMemberFailure>.failure(
          EditMemberFailure.setByAdministration,
        ),
      );
    });

    test('restricts and lifts each way of opening on its own', () async {
      for (final (service, api) in [
        (OpeningService.internet, Service.remoteOpen),
        (OpeningService.bluetooth, Service.bleOpen),
      ]) {
        when(
          () => restrictions.appMemberRestrictionsRestrictServiceFor(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            service: api,
          ),
        ).thenAnswer((_) async {});
        when(
          () => restrictions.appMemberRestrictionsLiftService(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            service: api,
          ),
        ).thenAnswer((_) async {});

        for (final allowed in [false, true]) {
          expect(
            await repository.setServiceAllowed(
              contractId: 'c1',
              unitId: 'un1',
              membershipId: 'm3',
              service: service,
              allowed: allowed,
            ),
            const Result<void, EditMemberFailure>.ok(null),
          );
        }
        verify(
          () => restrictions.appMemberRestrictionsRestrictServiceFor(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            service: api,
          ),
        ).called(1);
        verify(
          () => restrictions.appMemberRestrictionsLiftService(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            service: api,
          ),
        ).called(1);
      }
    });
  });
}
