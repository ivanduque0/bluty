import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/add_member_cubit.dart';
import 'package:bluty/features/unit/presentation/add_member_page.dart';
import 'package:bluty/features/unit/presentation/edit_member_cubit.dart';
import 'package:bluty/features/unit/presentation/edit_member_page.dart';
import 'package:bluty/features/unit/presentation/my_unit_page.dart';
import 'package:bluty/features/unit/presentation/unit_members_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockMembersCubit extends MockCubit<UnitMembersState>
    implements UnitMembersCubit;

class _MockAddCubit extends MockCubit<AddMemberState> implements AddMemberCubit;

class _MockEditCubit extends MockCubit<EditMemberState>
    implements EditMemberCubit;

UnitMember _member(
  String id,
  String name,
  MemberRole role, {
  String userId = 'other',
  String phone = '+584145550101',
  List<WeeklyWindow> schedule = const [],
  bool suspended = false,
}) => UnitMember(
  membershipId: id,
  userId: userId,
  fullName: name,
  phone: phone,
  role: role,
  scheduled: schedule.isNotEmpty,
  schedule: schedule,
  suspended: suspended,
  suspendedByAdministration: false,
);

void main() {
  late _MockProfileCubit profileCubit;
  late _MockMembersCubit members;

  final team = [
    _member(
      'm1',
      'María Pérez',
      MemberRole.primary,
      userId: 'u1',
      phone: '+584121234567',
    ),
    _member('m2', 'José Pérez', MemberRole.secondary),
    _member(
      'm3',
      'Luisa Rojas',
      MemberRole.employee,
      schedule: [
        for (final day in [
          Weekday.monday,
          Weekday.tuesday,
          Weekday.wednesday,
          Weekday.thursday,
          Weekday.friday,
        ])
          WeeklyWindow(day: day, start: '08:00', end: '14:00'),
      ],
    ),
    _member('m4', 'Carlos Gómez', MemberRole.employee, suspended: true),
  ];

  setUp(() {
    profileCubit = _MockProfileCubit();
    members = _MockMembersCubit();
    when(() => profileCubit.watch()).thenReturn(null);
    when(() => profileCubit.state).thenReturn(ProfileState.loaded(profile));
    when(
      () => members.load(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenAnswer((_) async {});
    when(members.reload).thenAnswer((_) async {});
    when(() => members.state).thenReturn(UnitMembersState.loaded(team));
    getIt
      ..registerFactory<ProfileCubit>(() => profileCubit)
      ..registerFactory<UnitMembersCubit>(() => members);
  });

  tearDown(getIt.reset);

  /// The app's routes: "Mi unidad" opened from Inicio, as in the app.
  Future<AppLocalizations> pumpUnit(WidgetTester tester) async {
    final router = GoRouter(routes: $appRoutes);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    unawaited(
      router.push(const MyUnitRoute(contractId: 'c1', unitId: 'un1').location),
    );
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('loads the unit it is opened for', (tester) async {
    await pumpUnit(tester);

    verify(() => members.load(contractId: 'c1', unitId: 'un1')).called(1);
  });

  testWidgets('says which unit and offers its two tabs: "Registro de accesos", '
      'not "Accesos" (that is what a user may open, when editing them)', (
    tester,
  ) async {
    final l10n = await pumpUnit(tester);

    expect(find.text(l10n.myUnit), findsOneWidget);
    expect(find.text('Apto 301 · Torres del Parque'), findsOneWidget);
    expect(find.text('Usuarios'), findsOneWidget);
    expect(find.text('Registro de accesos'), findsOneWidget);
    expect(find.text('Accesos'), findsNothing);
  });

  testWidgets('lists the users: oneself marked, then phone, schedule or '
      'suspended, and the role', (tester) async {
    final l10n = await pumpUnit(tester);

    expect(find.text(l10n.memberYou('María Pérez')), findsOneWidget);
    expect(find.text('+58 412 123 4567'), findsOneWidget);
    expect(find.text('+58 414 555 0101'), findsWidgets);
    expect(find.text('Lun–Vie 8:00–14:00'), findsOneWidget);
    expect(find.text(l10n.suspended), findsOneWidget);
    expect(find.widgetWithText(StatusChip, l10n.rolePrimary), findsOneWidget);
    expect(
      find.widgetWithText(StatusChip, l10n.roleEmployee),
      findsNWidgets(2),
    );
  });

  testWidgets('pulling down refreshes the users', (tester) async {
    when(members.refresh).thenAnswer((_) async {});
    await pumpUnit(tester);

    await tester.fling(find.text('José Pérez'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(members.refresh).called(1);
  });

  testWidgets('adds a user, and reloads the list once added', (tester) async {
    final add = _MockAddCubit();
    when(
      () => add.start(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenReturn(null);
    whenListen(
      add,
      Stream<AddMemberState>.fromFuture(
        Future<void>.delayed(const Duration(milliseconds: 100))
            .then((_) => const AddMemberState(added: true)),
      ),
      initialState: const AddMemberState(),
    );
    getIt.registerFactory<AddMemberCubit>(() => add);
    final l10n = await pumpUnit(tester);

    await tester.tap(find.text(l10n.addUser));
    await tester.pump();
    expect(find.byType(AddMemberPage), findsOneWidget);
    verify(() => add.start(contractId: 'c1', unitId: 'un1')).called(1);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.byType(AddMemberPage), findsNothing);
    verify(members.reload).called(1);
  });

  testWidgets('opens a user to edit, and reloads the list if anything '
      'changed', (tester) async {
    final edit = _MockEditCubit();
    when(
      () => edit.start(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenReturn(null);
    whenListen(
      edit,
      Stream<EditMemberState>.fromFuture(
        Future<void>.delayed(const Duration(milliseconds: 100)).then(
          (_) => EditMemberState(
            member: team[1],
            scheduled: false,
            schedule: const [],
            removed: true,
            changed: true,
          ),
        ),
      ),
      initialState: EditMemberState(
        member: team[1],
        scheduled: false,
        schedule: const [],
      ),
    );
    UnitMember? opened;
    getIt.registerFactoryParam<EditMemberCubit, UnitMember, void>((member, _) {
      opened = member;
      return edit;
    });
    await pumpUnit(tester);

    await tester.tap(find.text('José Pérez'));
    await tester.pump();
    expect(find.byType(EditMemberPage), findsOneWidget);
    expect(opened, team[1]);
    verify(() => edit.start(contractId: 'c1', unitId: 'un1')).called(1);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.byType(EditMemberPage), findsNothing);
    verify(members.reload).called(1);
  });

  testWidgets('opened by its address, without the user, "Editar usuario" goes '
      'to "Mi unidad"', (tester) async {
    final router = GoRouter(routes: $appRoutes);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    router.go(
      const EditMemberRoute(
        contractId: 'c1',
        unitId: 'un1',
        membershipId: 'm2',
      ).location,
    );
    await tester.pumpAndSettle();

    expect(find.byType(EditMemberPage), findsNothing);
    expect(find.byType(MyUnitPage), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/unit/c1/un1');
  });

  testWidgets("primaries can't be opened: only the administration manages "
      'them', (tester) async {
    final l10n = await pumpUnit(tester);

    await tester.tap(find.text(l10n.memberYou('María Pérez')));
    await tester.pumpAndSettle();

    expect(find.byType(EditMemberPage), findsNothing);
  });

  testWidgets('filters by role', (tester) async {
    final l10n = await pumpUnit(tester);
    expect(find.text(l10n.filterAll(4)), findsOneWidget);

    await tester.tap(find.text(l10n.filterEmployees));
    await tester.pumpAndSettle();

    expect(find.text('Luisa Rojas'), findsOneWidget);
    expect(find.text('Carlos Gómez'), findsOneWidget);
    expect(find.text('José Pérez'), findsNothing);

    await tester.tap(find.text(l10n.filterSecondaries));
    await tester.pumpAndSettle();

    expect(find.text('José Pérez'), findsOneWidget);
    expect(find.text('Luisa Rojas'), findsNothing);
  });

  testWidgets('without network, says it needs it and can retry', (
    tester,
  ) async {
    when(() => members.state)
        .thenReturn(const UnitMembersState.failed(UnitFailure.offline));
    final l10n = await pumpUnit(tester);

    expect(find.text(l10n.unitOffline), findsOneWidget);
    await tester.tap(find.text(l10n.retry));

    verify(members.reload).called(1);
  });

  testWidgets('says when the person can no longer manage the unit', (
    tester,
  ) async {
    when(() => members.state)
        .thenReturn(const UnitMembersState.failed(UnitFailure.notAllowed));
    final l10n = await pumpUnit(tester);

    expect(find.text(l10n.unitNotAllowed), findsOneWidget);
  });
}
