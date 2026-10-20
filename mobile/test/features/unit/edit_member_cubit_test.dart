import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/edit_member_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockUnits extends Mock implements UnitRepository;

const _saturday = WeeklyWindow(
  day: Weekday.saturday,
  start: '09:00',
  end: '12:00',
);
const _sunday = WeeklyWindow(day: Weekday.sunday, start: '10:00', end: '13:00');

const _luisa = UnitMember(
  membershipId: 'm3',
  userId: 'u3',
  fullName: 'Luisa Rojas',
  phone: '+584243001122',
  role: MemberRole.employee,
  scheduled: true,
  schedule: [_saturday],
  suspended: false,
  suspendedByAdministration: false,
);

const _restrictions = MemberRestrictions(
  gates: {'gym': RestrictedBy.administration},
);

void main() {
  late _MockUnits units;

  setUpAll(() {
    registerFallbackValue(MemberRole.secondary);
  });

  setUp(() {
    units = _MockUnits();
    when(
      () => units.restrictions(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
      ),
    ).thenAnswer((_) async => const Result.ok(_restrictions));
  });

  EditMemberCubit build() => EditMemberCubit(units, _luisa);

  EditMemberState loaded([UnitMember member = _luisa]) => EditMemberState(
    member: member,
    scheduled: member.scheduled,
    schedule: member.schedule,
    restrictionsStatus: RestrictionsStatus.loaded,
    restrictions: _restrictions,
  );

  void updateReturns(Result<UnitMember, EditMemberFailure> result) => when(
    () => units.updateMember(
      contractId: 'c1',
      unitId: 'un1',
      membershipId: any(named: 'membershipId'),
      role: any(named: 'role'),
      schedule: any(named: 'schedule'),
    ),
  ).thenAnswer((_) async => result);

  blocTest<EditMemberCubit, EditMemberState>(
    "starts with the member as they are, then reads what they can't open",
    build: build,
    act: (cubit) => cubit.start(contractId: 'c1', unitId: 'un1'),
    expect: () => [loaded()],
  );

  blocTest<EditMemberCubit, EditMemberState>(
    "without the restrictions, says so; they're retried",
    setUp: () => when(
      () => units.restrictions(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
      ),
    ).thenAnswer((_) async => const Result.failure(EditMemberFailure.offline)),
    build: build,
    act: (cubit) => cubit.start(contractId: 'c1', unitId: 'un1'),
    expect: () => [
      loaded().copyWith(
        restrictionsStatus: RestrictionsStatus.failed,
        restrictions: const MemberRestrictions(),
      ),
    ],
  );

  group('role', () {
    blocTest<EditMemberCubit, EditMemberState>(
      'is saved at once, and "Mi unidad" will reload',
      setUp: () =>
          updateReturns(Result.ok(_luisa.copyWith(role: MemberRole.secondary))),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.roleChanged(MemberRole.secondary);
      },
      skip: 2,
      expect: () => [
        loaded().copyWith(busy: true),
        loaded(_luisa.copyWith(role: MemberRole.secondary))
            .copyWith(changed: true),
      ],
      verify: (_) => verify(
        () => units.updateMember(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          role: MemberRole.secondary,
        ),
      ).called(1),
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'the same role sends nothing',
      build: build,
      seed: loaded,
      act: (cubit) => cubit.roleChanged(MemberRole.employee),
      expect: () => <EditMemberState>[],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'without slots left, says so and keeps the role',
      setUp: () =>
          updateReturns(const Result.failure(EditMemberFailure.limitReached)),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.roleChanged(MemberRole.secondary);
      },
      skip: 3,
      expect: () => [
        loaded().copyWith(failure: EditMemberFailure.limitReached),
      ],
    );
  });

  group('schedule', () {
    blocTest<EditMemberCubit, EditMemberState>(
      'a window added is saved with the others',
      setUp: () => updateReturns(
        Result.ok(_luisa.copyWith(schedule: const [_saturday, _sunday])),
      ),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.scheduleChanged(const [_saturday, _sunday]);
      },
      skip: 3,
      expect: () => [
        loaded(_luisa.copyWith(schedule: const [_saturday, _sunday]))
            .copyWith(changed: true),
      ],
      verify: (_) => verify(
        () => units.updateMember(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          schedule: const [_saturday, _sunday],
        ),
      ).called(1),
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'removing the last window saves nothing: no hours would mean at any '
      'time',
      build: build,
      seed: loaded,
      act: (cubit) => cubit.scheduleChanged(const []),
      expect: () => [loaded().copyWith(schedule: const [])],
      verify: (_) => verifyNever(
        () => units.updateMember(
          contractId: any(named: 'contractId'),
          unitId: any(named: 'unitId'),
          membershipId: any(named: 'membershipId'),
          schedule: any(named: 'schedule'),
        ),
      ),
    );

    blocTest<EditMemberCubit, EditMemberState>(
      '"Siempre" is saved as no hours',
      setUp: () => updateReturns(
        Result.ok(_luisa.copyWith(scheduled: false, schedule: const [])),
      ),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.scheduledChanged(scheduled: false);
      },
      skip: 3,
      expect: () => [
        loaded(_luisa.copyWith(scheduled: false, schedule: const []))
            .copyWith(changed: true),
      ],
      verify: (_) => verify(
        () => units.updateMember(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          schedule: const [],
        ),
      ).called(1),
    );

    blocTest<EditMemberCubit, EditMemberState>(
      '"Por horario" waits for a first window',
      build: () => EditMemberCubit(
        units,
        _luisa.copyWith(scheduled: false, schedule: []),
      ),
      act: (cubit) => cubit.scheduledChanged(scheduled: true),
      expect: () => [
        EditMemberState(
          member: _luisa.copyWith(scheduled: false, schedule: const []),
          scheduled: true,
          schedule: const [],
        ),
      ],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'going back to "Siempre" before adding a window sends nothing: it '
      'already is',
      build: () => EditMemberCubit(
        units,
        _luisa.copyWith(scheduled: false, schedule: []),
      ),
      act: (cubit) async {
        await cubit.scheduledChanged(scheduled: true);
        await cubit.scheduledChanged(scheduled: false);
      },
      skip: 1,
      expect: () => [
        EditMemberState(
          member: _luisa.copyWith(scheduled: false, schedule: const []),
          scheduled: false,
          schedule: const [],
        ),
      ],
      verify: (_) => verifyNever(
        () => units.updateMember(
          contractId: any(named: 'contractId'),
          unitId: any(named: 'unitId'),
          membershipId: any(named: 'membershipId'),
          schedule: any(named: 'schedule'),
        ),
      ),
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'a role saved keeps "Por horario" chosen while it has no window yet',
      setUp: () => updateReturns(
        Result.ok(
          _luisa.copyWith(
            role: MemberRole.secondary,
            scheduled: false,
            schedule: const [],
          ),
        ),
      ),
      build: () => EditMemberCubit(
        units,
        _luisa.copyWith(scheduled: false, schedule: []),
      ),
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await Future<void>.delayed(Duration.zero);
        await cubit.scheduledChanged(scheduled: true);
        await cubit.roleChanged(MemberRole.secondary);
      },
      verify: (cubit) {
        expect(cubit.state.member.role, MemberRole.secondary);
        expect(cubit.state.scheduled, isTrue);
        expect(cubit.state.schedule, isEmpty);
      },
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'a role saved keeps the last window removed, still unsaved',
      setUp: () =>
          updateReturns(Result.ok(_luisa.copyWith(role: MemberRole.secondary))),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await Future<void>.delayed(Duration.zero);
        await cubit.scheduleChanged(const []);
        await cubit.roleChanged(MemberRole.secondary);
      },
      verify: (cubit) {
        expect(cubit.state.member.schedule, const [_saturday]);
        expect(cubit.state.scheduled, isTrue);
        expect(cubit.state.schedule, isEmpty);
      },
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'a refused change goes back to what is saved',
      setUp: () => updateReturns(
        const Result.failure(EditMemberFailure.invalidSchedule),
      ),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.scheduleChanged(const [_saturday, _sunday]);
      },
      skip: 3,
      expect: () => [
        loaded().copyWith(failure: EditMemberFailure.invalidSchedule),
      ],
    );
  });

  group('suspending', () {
    blocTest<EditMemberCubit, EditMemberState>(
      'suspends and reactivates',
      setUp: () {
        when(
          () => units.setSuspended(
            contractId: 'c1',
            unitId: 'un1',
            membershipId: 'm3',
            suspended: true,
          ),
        ).thenAnswer((_) async => Result.ok(_luisa.copyWith(suspended: true)));
      },
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.setSuspended(suspended: true);
      },
      skip: 3,
      expect: () => [
        loaded(_luisa.copyWith(suspended: true)).copyWith(changed: true),
      ],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      "doesn't try to undo the administration's suspension",
      build: () => EditMemberCubit(
        units,
        _luisa.copyWith(suspended: true, suspendedByAdministration: true),
      ),
      act: (cubit) => cubit.setSuspended(suspended: false),
      expect: () => <EditMemberState>[],
    );
  });

  blocTest<EditMemberCubit, EditMemberState>(
    'removing them closes the screen',
    setUp: () => when(
      () => units.removeMember(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm3',
      ),
    ).thenAnswer((_) async => const Result.ok(null)),
    build: build,
    seed: loaded,
    act: (cubit) async {
      cubit.start(contractId: 'c1', unitId: 'un1');
      await cubit.remove();
    },
    skip: 3,
    expect: () => [loaded().copyWith(removed: true, changed: true)],
  );

  group('accesses', () {
    blocTest<EditMemberCubit, EditMemberState>(
      'restricting a gate',
      setUp: () => when(
        () => units.setGateAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          gateId: 'garage',
          allowed: false,
        ),
      ).thenAnswer((_) async => const Result.ok(null)),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.setGateAllowed('garage', allowed: false);
      },
      skip: 3,
      expect: () => [
        loaded().copyWith(
          restrictions: const MemberRestrictions(
            gates: {
              'gym': RestrictedBy.administration,
              'garage': RestrictedBy.primary,
            },
          ),
        ),
      ],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      "the administration's restriction can't be lifted",
      build: build,
      seed: loaded,
      act: (cubit) => cubit.setGateAllowed('gym', allowed: true),
      expect: () => <EditMemberState>[],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'allowing internet opening again',
      setUp: () => when(
        () => units.setServiceAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          service: OpeningService.internet,
          allowed: true,
        ),
      ).thenAnswer((_) async => const Result.ok(null)),
      build: build,
      seed: () => loaded().copyWith(
        restrictions: _restrictions.copyWith(
          services: {OpeningService.internet: RestrictedBy.primary},
        ),
      ),
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.setServiceAllowed(OpeningService.internet, allowed: true);
      },
      skip: 3,
      expect: () => [loaded()],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      'restricting Bluetooth opening leaves internet as it is',
      setUp: () => when(
        () => units.setServiceAllowed(
          contractId: 'c1',
          unitId: 'un1',
          membershipId: 'm3',
          service: OpeningService.bluetooth,
          allowed: false,
        ),
      ).thenAnswer((_) async => const Result.ok(null)),
      build: build,
      seed: loaded,
      act: (cubit) async {
        cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.setServiceAllowed(OpeningService.bluetooth, allowed: false);
      },
      skip: 3,
      expect: () => [
        loaded().copyWith(
          restrictions: _restrictions.copyWith(
            services: {OpeningService.bluetooth: RestrictedBy.primary},
          ),
        ),
      ],
    );

    blocTest<EditMemberCubit, EditMemberState>(
      "the administration's restriction on a way of opening can't be lifted",
      build: build,
      seed: () => loaded().copyWith(
        restrictions: _restrictions.copyWith(
          services: {OpeningService.bluetooth: RestrictedBy.administration},
        ),
      ),
      act: (cubit) =>
          cubit.setServiceAllowed(OpeningService.bluetooth, allowed: true),
      expect: () => <EditMemberState>[],
    );
  });
}
