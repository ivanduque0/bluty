import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/presentation/unit_members_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockUnits extends Mock implements UnitRepository;

class _MockScheduler extends Mock implements SyncScheduler;

const _luisa = UnitMember(
  membershipId: 'm2',
  userId: 'u2',
  fullName: 'Luisa Rojas',
  phone: '+584243001122',
  role: MemberRole.employee,
  scheduled: false,
  schedule: [],
  suspended: false,
  suspendedByAdministration: false,
);

void main() {
  late _MockUnits units;
  late _MockScheduler scheduler;

  setUp(() {
    units = _MockUnits();
    scheduler = _MockScheduler();
  });

  void respond(Result<List<UnitMember>, UnitFailure> result) =>
      when(() => units.members(contractId: 'c1', unitId: 'un1'))
          .thenAnswer((_) async => result);

  blocTest<UnitMembersCubit, UnitMembersState>(
    "loads the unit's members, and syncs to have the contract's limits fresh",
    setUp: () => respond(const Result.ok([_luisa])),
    build: () => UnitMembersCubit(units, scheduler),
    act: (cubit) => cubit.load(contractId: 'c1', unitId: 'un1'),
    expect: () => const [
      UnitMembersState.loading(),
      UnitMembersState.loaded([_luisa]),
    ],
    verify: (_) => verify(scheduler.syncNow).called(1),
  );

  blocTest<UnitMembersCubit, UnitMembersState>(
    'says why it could not',
    setUp: () => respond(const Result.failure(UnitFailure.offline)),
    build: () => UnitMembersCubit(units, scheduler),
    act: (cubit) => cubit.load(contractId: 'c1', unitId: 'un1'),
    expect: () => const [
      UnitMembersState.loading(),
      UnitMembersState.failed(UnitFailure.offline),
    ],
  );

  blocTest<UnitMembersCubit, UnitMembersState>(
    'pulling to refresh syncs and reloads, keeping the list while it does',
    setUp: () {
      respond(const Result.ok([_luisa]));
      when(scheduler.refresh).thenAnswer((_) async => true);
    },
    build: () => UnitMembersCubit(units, scheduler),
    act: (cubit) async {
      await cubit.load(contractId: 'c1', unitId: 'un1');
      await cubit.refresh();
    },
    expect: () => const [
      UnitMembersState.loading(),
      UnitMembersState.loaded([_luisa]),
    ],
    verify: (_) {
      verify(scheduler.refresh).called(1);
      verify(() => units.members(contractId: 'c1', unitId: 'un1')).called(2);
    },
  );

  blocTest<UnitMembersCubit, UnitMembersState>(
    'reloads the same unit (after adding, editing or removing someone)',
    setUp: () => respond(const Result.ok([_luisa])),
    build: () => UnitMembersCubit(units, scheduler),
    act: (cubit) async {
      await cubit.load(contractId: 'c1', unitId: 'un1');
      await cubit.reload();
    },
    skip: 2,
    expect: () => const [
      UnitMembersState.loading(),
      UnitMembersState.loaded([_luisa]),
    ],
    verify: (_) =>
        verify(() => units.members(contractId: 'c1', unitId: 'un1')).called(2),
  );
}
