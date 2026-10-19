import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/phone_lookup.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/presentation/add_member_cubit.dart';
import 'package:bluty/features/unit/presentation/add_member_page.dart';
import 'package:bluty/features/unit/presentation/weekly_schedule_editor.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockAddCubit extends MockCubit<AddMemberState> implements AddMemberCubit;

const _phone = '+584145550101';
const _known = PhoneLookup(
  phone: _phone,
  existingName: 'José P.',
  alreadyInUnit: false,
);

UnitMember _member(String id, MemberRole role) => UnitMember(
  membershipId: id,
  userId: id,
  fullName: 'Someone $id',
  phone: '+58414000000$id',
  role: role,
  scheduled: false,
  schedule: const [],
  suspended: false,
  suspendedByAdministration: false,
);

void main() {
  late _MockProfileCubit profileCubit;
  late _MockAddCubit cubit;
  late bool? popped;

  // Limits 2 / 4 / 3; two secondaries already: 2 of 4 left.
  final limited = profile.copyWith(
    memberships: [
      profile.memberships.single.copyWith(
        limits: const MemberLimits(primary: 2, secondary: 4, employee: 3),
      ),
    ],
  );
  final members = [
    _member('1', MemberRole.primary),
    _member('2', MemberRole.secondary),
    _member('3', MemberRole.secondary),
  ];

  setUpAll(() {
    registerFallbackValue(MemberRole.secondary);
  });

  setUp(() {
    popped = null;
    profileCubit = _MockProfileCubit();
    cubit = _MockAddCubit();
    when(() => profileCubit.watch()).thenReturn(null);
    when(() => profileCubit.state).thenReturn(ProfileState.loaded(limited));
    when(
      () => cubit.start(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenReturn(null);
    when(() => cubit.lookUp(any())).thenAnswer((_) async {});
    when(cubit.phoneEdited).thenReturn(null);
    when(() => cubit.roleChanged(any())).thenReturn(null);
    when(() => cubit.scheduledChanged(scheduled: any(named: 'scheduled')))
        .thenReturn(null);
    when(() => cubit.nameChanged(any())).thenReturn(null);
    when(() => cubit.submit(slotsLeft: any(named: 'slotsLeft')))
        .thenAnswer((_) async {});
    when(() => cubit.state).thenReturn(const AddMemberState());
    getIt
      ..registerFactory<ProfileCubit>(() => profileCubit)
      ..registerFactory<AddMemberCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpAdd(
    WidgetTester tester, {
    bool withMembers = true,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('unit'),
          routes: [
            GoRoute(
              path: 'add',
              builder: (_, _) => AddMemberPage(
                contractId: 'c1',
                unitId: 'un1',
                members: withMembers ? members : null,
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    unawaited(router.push<bool>('/add').then((value) => popped = value));
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('starts for the unit it is opened for', (tester) async {
    await pumpAdd(tester);

    verify(() => cubit.start(contractId: 'c1', unitId: 'un1')).called(1);
  });

  testWidgets('looks the phone up with its country code once complete', (
    tester,
  ) async {
    await pumpAdd(tester);

    await tester.enterText(find.byType(TextField).first, '0414 555 0101');
    await tester.pump(const Duration(seconds: 1));

    verify(() => cubit.lookUp(_phone)).called(1);
  });

  testWidgets('a keystroke that leaves the same number looks up nothing new', (
    tester,
  ) async {
    await pumpAdd(tester);
    final field = find.byType(TextField).first;

    await tester.enterText(field, '0414 555 0101');
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(field, '0414 555 0101 ');
    await tester.pump(const Duration(seconds: 1));

    verify(() => cubit.lookUp(_phone)).called(1);
    // Only when the number first changed, not for the space.
    verify(cubit.phoneEdited).called(1);
  });

  testWidgets('without the members (opened by its address) it still works, '
      'without the slots', (tester) async {
    final l10n = await pumpAdd(tester, withMembers: false);

    expect(find.text(l10n.addToUnit), findsOneWidget);
    expect(find.text(l10n.slotsSecondary(2, 4)), findsNothing);
  });

  testWidgets('by schedule without hours says to add some', (tester) async {
    when(() => cubit.state).thenReturn(const AddMemberState(scheduled: true));
    final l10n = await pumpAdd(tester);

    expect(find.text(l10n.scheduleEmpty), findsOneWidget);
  });

  testWidgets('shows who it is when the phone already uses Bluty', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const AddMemberState(
        phone: _phone,
        lookupStatus: LookupStatus.found,
        lookup: _known,
      ),
    );
    final l10n = await pumpAdd(tester);

    expect(find.text('José P.'), findsOneWidget);
    expect(find.text(l10n.lookupExisting), findsOneWidget);
  });

  testWidgets('asks the name of someone new', (tester) async {
    when(() => cubit.state).thenReturn(
      const AddMemberState(
        phone: _phone,
        lookupStatus: LookupStatus.found,
        lookup: PhoneLookup(
          phone: _phone,
          existingName: null,
          alreadyInUnit: false,
        ),
      ),
    );
    final l10n = await pumpAdd(tester);

    expect(find.text(l10n.lookupNew), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'José Pérez');

    verify(() => cubit.nameChanged('José Pérez')).called(1);
  });

  testWidgets('says the slots left for the chosen role', (tester) async {
    final l10n = await pumpAdd(tester);

    expect(find.text(l10n.slotsSecondary(2, 4)), findsOneWidget);
  });

  testWidgets('by schedule shows the editor', (tester) async {
    when(() => cubit.state).thenReturn(const AddMemberState(scheduled: true));
    await pumpAdd(tester);

    expect(find.byType(WeeklyScheduleEditor), findsOneWidget);
  });

  testWidgets('adds with the slots left, and goes back when added', (
    tester,
  ) async {
    final states = StreamController<AddMemberState>();
    addTearDown(states.close);
    whenListen(
      cubit,
      states.stream,
      initialState: const AddMemberState(
        phone: _phone,
        lookupStatus: LookupStatus.found,
        lookup: _known,
      ),
    );
    when(() => cubit.submit(slotsLeft: any(named: 'slotsLeft')))
        .thenAnswer((_) async => states.add(const AddMemberState(added: true)));
    final l10n = await pumpAdd(tester);

    await tester.tap(find.text(l10n.addToUnit));
    await tester.pumpAndSettle();

    verify(() => cubit.submit(slotsLeft: 2)).called(1);
    expect(popped, isTrue);
  });

  testWidgets('explains a refusal', (tester) async {
    when(() => cubit.state).thenReturn(
      const AddMemberState(
        phone: _phone,
        lookupStatus: LookupStatus.found,
        lookup: _known,
        failure: AddMemberFailure.limitReached,
      ),
    );
    final l10n = await pumpAdd(tester);

    expect(find.text(l10n.addLimitReached), findsOneWidget);
  });
}
