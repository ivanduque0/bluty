import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/phone_lookup.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/add_member_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockUnits extends Mock implements UnitRepository;

class _MockScheduler extends Mock implements SyncScheduler;

const _phone = '+584145550101';
const _known = PhoneLookup(
  phone: _phone,
  existingName: 'José P.',
  alreadyInUnit: false,
);
const _new = PhoneLookup(
  phone: _phone,
  existingName: null,
  alreadyInUnit: false,
);
const _inUnit = PhoneLookup(
  phone: _phone,
  existingName: 'José P.',
  alreadyInUnit: true,
);
const _saturday = WeeklyWindow(
  day: Weekday.saturday,
  start: '09:00',
  end: '12:00',
);

void main() {
  late _MockUnits units;
  late _MockScheduler scheduler;

  setUpAll(() => registerFallbackValue(MemberRole.secondary));

  setUp(() {
    units = _MockUnits();
    scheduler = _MockScheduler();
  });

  void lookUpReturns(Result<PhoneLookup, AddMemberFailure> result) =>
      when(() => units.lookUp(contractId: 'c1', unitId: 'un1', phone: _phone))
          .thenAnswer((_) async => result);

  void addReturns(Result<void, AddMemberFailure> result) => when(
    () => units.addMember(
      contractId: any(named: 'contractId'),
      unitId: any(named: 'unitId'),
      phone: any(named: 'phone'),
      role: any(named: 'role'),
      schedule: any(named: 'schedule'),
      fullName: any(named: 'fullName'),
    ),
  ).thenAnswer((_) async => result);

  AddMemberCubit build() =>
      AddMemberCubit(units, scheduler)..start(contractId: 'c1', unitId: 'un1');

  test('syncs on entering, to have the limits fresh', () {
    build();

    verify(scheduler.syncNow).called(1);
  });

  blocTest<AddMemberCubit, AddMemberState>(
    'looks the phone up once, and says who it is',
    setUp: () => lookUpReturns(const Result.ok(_known)),
    build: build,
    act: (cubit) async {
      await cubit.lookUp(_phone);
      await cubit.lookUp(_phone);
    },
    expect: () => const [
      AddMemberState(phone: _phone, lookupStatus: LookupStatus.searching),
      AddMemberState(
        phone: _phone,
        lookupStatus: LookupStatus.found,
        lookup: _known,
      ),
    ],
    verify: (_) => verify(
      () => units.lookUp(contractId: 'c1', unitId: 'un1', phone: _phone),
    ).called(1),
  );

  blocTest<AddMemberCubit, AddMemberState>(
    'a failed look-up says why',
    setUp: () =>
        lookUpReturns(const Result.failure(AddMemberFailure.tooManyLookups)),
    build: build,
    act: (cubit) => cubit.lookUp(_phone),
    skip: 1,
    expect: () => const [
      AddMemberState(
        phone: _phone,
        lookupStatus: LookupStatus.failed,
        lookupFailure: AddMemberFailure.tooManyLookups,
      ),
    ],
  );

  test('a failed look-up keeps its reason while choosing the rest', () async {
    lookUpReturns(const Result.failure(AddMemberFailure.tooManyLookups));
    final cubit = build();
    await cubit.lookUp(_phone);

    cubit
      ..roleChanged(MemberRole.employee)
      ..scheduledChanged(scheduled: true)
      ..scheduleChanged([_saturday])
      ..nameChanged('José');

    expect(cubit.state.lookupFailure, AddMemberFailure.tooManyLookups);
  });

  test('a failed look-up can be tried again', () async {
    lookUpReturns(const Result.failure(AddMemberFailure.offline));
    final cubit = build();
    await cubit.lookUp(_phone);
    lookUpReturns(const Result.ok(_known));

    await cubit.lookUp(_phone);

    expect(cubit.state.lookup, _known);
    verify(() => units.lookUp(contractId: 'c1', unitId: 'un1', phone: _phone))
        .called(2);
  });

  test(
    'an answer that arrives after the phone was edited is ignored',
    () async {
      final answer = Completer<Result<PhoneLookup, AddMemberFailure>>();
      when(() => units.lookUp(contractId: 'c1', unitId: 'un1', phone: _phone))
          .thenAnswer((_) => answer.future);
      final cubit = build();

      final lookingUp = cubit.lookUp(_phone);
      cubit.phoneEdited();
      answer.complete(const Result.ok(_known));
      await lookingUp;

      expect(cubit.state, const AddMemberState());
    },
  );

  test('adding twice while it adds sends it once', () async {
    lookUpReturns(const Result.ok(_known));
    final added = Completer<Result<void, AddMemberFailure>>();
    when(
      () => units.addMember(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
        phone: any(named: 'phone'),
        role: any(named: 'role'),
        schedule: any(named: 'schedule'),
        fullName: any(named: 'fullName'),
      ),
    ).thenAnswer((_) => added.future);
    final cubit = build();
    await cubit.lookUp(_phone);

    final first = cubit.submit(slotsLeft: 1);
    final second = cubit.submit(slotsLeft: 1);
    added.complete(const Result.ok(null));
    await Future.wait([first, second]);

    verify(
      () => units.addMember(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
        phone: any(named: 'phone'),
        role: any(named: 'role'),
        schedule: any(named: 'schedule'),
        fullName: any(named: 'fullName'),
      ),
    ).called(1);
  });

  blocTest<AddMemberCubit, AddMemberState>(
    'editing the phone forgets the previous look-up',
    setUp: () => lookUpReturns(const Result.ok(_known)),
    build: build,
    act: (cubit) async {
      await cubit.lookUp(_phone);
      cubit.phoneEdited();
    },
    skip: 2,
    expect: () => const [AddMemberState()],
  );

  group('can add', () {
    test('a known phone, with a role, at any time', () async {
      lookUpReturns(const Result.ok(_known));
      final cubit = build();
      await cubit.lookUp(_phone);

      expect(cubit.state.canSubmit(slotsLeft: 1), isTrue);
    });

    test('not without slots left for the role', () async {
      lookUpReturns(const Result.ok(_known));
      final cubit = build();
      await cubit.lookUp(_phone);

      expect(cubit.state.canSubmit(slotsLeft: 0), isFalse);
      expect(cubit.state.canSubmit(slotsLeft: null), isTrue);
    });

    test('a new phone only with a name', () async {
      lookUpReturns(const Result.ok(_new));
      final cubit = build();
      await cubit.lookUp(_phone);
      expect(cubit.state.canSubmit(slotsLeft: 1), isFalse);

      cubit.nameChanged('  José Pérez ');

      expect(cubit.state.canSubmit(slotsLeft: 1), isTrue);
    });

    test('not someone already in the unit', () async {
      lookUpReturns(const Result.ok(_inUnit));
      final cubit = build();
      await cubit.lookUp(_phone);

      expect(cubit.state.canSubmit(slotsLeft: 1), isFalse);
    });

    test('by schedule only with some hours', () async {
      lookUpReturns(const Result.ok(_known));
      final cubit = build();
      await cubit.lookUp(_phone);
      cubit.scheduledChanged(scheduled: true);
      expect(cubit.state.canSubmit(slotsLeft: 1), isFalse);

      cubit.scheduleChanged([_saturday]);

      expect(cubit.state.canSubmit(slotsLeft: 1), isTrue);
    });

    test('not before the phone was looked up', () {
      expect(build().state.canSubmit(slotsLeft: 1), isFalse);
    });
  });

  group('adding', () {
    test('sends the role, the schedule only when by schedule, and the name '
        'only for a new person', () async {
      lookUpReturns(const Result.ok(_new));
      addReturns(const Result.ok(null));
      final cubit = build();
      await cubit.lookUp(_phone);
      cubit
        ..nameChanged(' José Pérez ')
        ..roleChanged(MemberRole.employee)
        ..scheduleChanged([_saturday]);

      await cubit.submit(slotsLeft: 1);

      verify(
        () => units.addMember(
          contractId: 'c1',
          unitId: 'un1',
          phone: _phone,
          role: MemberRole.employee,
          // Not by schedule: the hours typed are not sent.
          schedule: const [],
          fullName: 'José Pérez',
        ),
      ).called(1);
      expect(cubit.state.added, isTrue);
    });

    test('a known phone is added without a name, by schedule', () async {
      lookUpReturns(const Result.ok(_known));
      addReturns(const Result.ok(null));
      final cubit = build();
      await cubit.lookUp(_phone);
      cubit
        ..scheduledChanged(scheduled: true)
        ..scheduleChanged([_saturday]);

      await cubit.submit(slotsLeft: 1);

      verify(
        () => units.addMember(
          contractId: 'c1',
          unitId: 'un1',
          phone: _phone,
          role: MemberRole.secondary,
          schedule: const [_saturday],
        ),
      ).called(1);
    });

    test('says why it could not', () async {
      lookUpReturns(const Result.ok(_known));
      addReturns(const Result.failure(AddMemberFailure.limitReached));
      final cubit = build();
      await cubit.lookUp(_phone);

      await cubit.submit(slotsLeft: 1);

      expect(cubit.state.added, isFalse);
      expect(cubit.state.submitting, isFalse);
      expect(cubit.state.failure, AddMemberFailure.limitReached);
    });

    test('does nothing while it cannot add', () async {
      final cubit = build();

      await cubit.submit(slotsLeft: 1);

      verifyNever(
        () => units.addMember(
          contractId: any(named: 'contractId'),
          unitId: any(named: 'unitId'),
          phone: any(named: 'phone'),
          role: any(named: 'role'),
          schedule: any(named: 'schedule'),
          fullName: any(named: 'fullName'),
        ),
      );
    });
  });
}
