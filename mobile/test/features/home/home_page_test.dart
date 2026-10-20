import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/contracts_page.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/home/presentation/profile_page.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/presentation/appearance_cubit.dart';
import 'package:bluty/features/settings/presentation/biometric_cubit.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/features/unit/presentation/my_unit_page.dart';
import 'package:bluty/features/unit/presentation/unit_members_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockSessionCubit extends MockCubit<SessionState> implements SessionCubit;

class _MockBiometricCubit extends MockCubit<BiometricState>
    implements BiometricCubit;

class _MockAppearanceCubit extends MockCubit<AppAppearance>
    implements AppearanceCubit;

class _MockMembersCubit extends MockCubit<UnitMembersState>
    implements UnitMembersCubit;

void main() {
  late _MockProfileCubit cubit;
  late _MockSessionCubit session;
  late _MockAppearanceCubit appearance;

  /// Synced an hour ago, valid 7 days: 6 whole days left.
  final fresh = profile.copyWith(
    validity: SyncValidity(
      syncedAt: DateTime.now().subtract(const Duration(hours: 1)),
      validityDays: 7,
    ),
  );
  final chacao = fresh.memberships.single.copyWith(
    id: 'm2',
    role: MemberRole.employee,
    unitLabel: 'Piso 5',
    contractId: 'c2',
    contractName: 'Oficinas Chacao',
  );

  setUp(() {
    cubit = _MockProfileCubit();
    session = _MockSessionCubit();
    appearance = _MockAppearanceCubit();
    when(() => appearance.state).thenReturn(AppAppearance.system);
    when(() => cubit.watch()).thenReturn(null);
    when(() => session.logout()).thenAnswer((_) async {});
    when(() => session.state).thenReturn(const SessionState.authenticated());
    getIt.registerFactory<ProfileCubit>(() => cubit);
    final biometrics = _MockBiometricCubit();
    when(biometrics.load).thenAnswer((_) async {});
    when(() => biometrics.state).thenReturn(const BiometricState());
    getIt.registerFactory<BiometricCubit>(() => biometrics);
    final members = _MockMembersCubit();
    when(
      () => members.load(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenAnswer((_) async {});
    when(() => members.state).thenReturn(const UnitMembersState.loaded([]));
    getIt.registerFactory<UnitMembersCubit>(() => members);
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpHome(WidgetTester tester) async {
    // App-wide in the app (see BlutyApp).
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>.value(value: session),
          BlocProvider<AppearanceCubit>.value(value: appearance),
        ],
        child: MaterialApp.router(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(routes: $appRoutes),
        ),
      ),
    );
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('greets by first name with the initials', (tester) async {
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    await pumpHome(tester);

    expect(find.text('María'), findsOneWidget);
    expect(find.text('MP'), findsOneWidget);
  });

  testWidgets('shows the active contract with its unit and role', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.activeContract.toUpperCase()), findsOneWidget);
    expect(find.text('Torres del Parque'), findsOneWidget);
    expect(find.text('Apto 301 · ${l10n.rolePrimary}'), findsOneWidget);
    expect(find.byType(StatusChip), findsNothing);
  });

  testWidgets('shows the contract chosen on this phone', (tester) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          memberships: [fresh.memberships.single, chacao],
          activeMembershipId: 'm2',
        ),
      ),
    );
    final l10n = await pumpHome(tester);

    expect(find.text('Oficinas Chacao'), findsOneWidget);
    expect(find.text('Piso 5 · ${l10n.roleEmployee}'), findsOneWidget);
    expect(find.text('Torres del Parque'), findsNothing);
  });

  testWidgets('marks a suspended membership', (tester) async {
    final suspended = fresh.copyWith(
      memberships: <Membership>[
        fresh.memberships.single.copyWith(suspended: true),
      ],
    );
    when(() => cubit.state).thenReturn(ProfileState.loaded(suspended));
    final l10n = await pumpHome(tester);

    expect(find.widgetWithText(StatusChip, l10n.suspended), findsOneWidget);
  });

  testWidgets('offers changing the contract only with more than one, and '
      'opens the list', (tester) async {
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    final l10n = await pumpHome(tester);
    expect(find.text(l10n.changeContract(1)), findsNothing);

    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(memberships: [fresh.memberships.single, chacao]),
      ),
    );
    await pumpHome(tester);
    await tester.tap(find.text(l10n.changeContract(2)));
    await tester.pumpAndSettle();

    expect(find.byType(ContractsPage), findsOneWidget);
  });

  testWidgets('says how many days the data stays valid offline', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.dataValid(6)), findsOneWidget);
    expect(
      find.text('Datos al día · válidos 6 días más sin internet'),
      findsOneWidget,
    );
  });

  testWidgets('says when the data expired', (tester) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          validity: SyncValidity(
            syncedAt: DateTime.now().subtract(const Duration(days: 8)),
            validityDays: 7,
          ),
        ),
      ),
    );
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.dataExpiredTitle), findsOneWidget);
    expect(find.text(l10n.updateNow), findsOneWidget);
  });

  testWidgets('the warning to update comes first, above the contract', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          validity: SyncValidity(
            syncedAt: DateTime.now().subtract(const Duration(days: 5)),
            validityDays: 7,
          ),
        ),
      ),
    );
    final l10n = await pumpHome(tester);

    expect(
      tester.getTopLeft(find.text(l10n.dataExpiring(1))).dy,
      lessThan(tester.getTopLeft(find.text('Torres del Parque')).dy),
    );
  });

  testWidgets('"Actualizar ahora" syncs right away', (tester) async {
    when(cubit.refresh).thenAnswer((_) async => true);
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          validity: SyncValidity(
            syncedAt: DateTime.now().subtract(const Duration(days: 5)),
            validityDays: 7,
          ),
        ),
      ),
    );
    final l10n = await pumpHome(tester);

    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();

    verify(cubit.refresh).called(1);
  });

  testWidgets('turns to expired when the time comes, while Inicio stays open', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          validity: SyncValidity(
            syncedAt: DateTime.now()
                .subtract(const Duration(days: 7))
                .add(const Duration(seconds: 1)),
            validityDays: 7,
          ),
        ),
      ),
    );
    final l10n = await pumpHome(tester);
    expect(find.text(l10n.dataExpiring(0)), findsOneWidget);

    // Real time passes; then the line's timer fires.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1500)),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.text(l10n.dataExpiredTitle), findsOneWidget);
  });

  testWidgets('says when there are no units', (tester) async {
    when(() => cubit.state)
        .thenReturn(ProfileState.loaded(fresh.copyWith(memberships: [])));
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.noUnits), findsOneWidget);
  });

  testWidgets('pulling down refreshes (a sync)', (tester) async {
    when(cubit.refresh).thenAnswer((_) async => true);
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    await pumpHome(tester);

    await tester.fling(find.text('María'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(cubit.refresh).called(1);
  });

  testWidgets('offers My unit to an active primary of the active contract', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.myUnit), findsOneWidget);
    expect(find.text(l10n.myUnitSubtitle), findsOneWidget);

    await tester.tap(find.text(l10n.myUnit));
    await tester.pumpAndSettle();

    expect(find.byType(MyUnitPage), findsOneWidget);
  });

  testWidgets('not to secondary members and employees', (tester) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          memberships: [
            fresh.memberships.single.copyWith(role: MemberRole.secondary),
          ],
        ),
      ),
    );
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.myUnit), findsNothing);
  });

  testWidgets('not to a suspended primary', (tester) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        fresh.copyWith(
          memberships: [fresh.memberships.single.copyWith(suspended: true)],
        ),
      ),
    );
    final l10n = await pumpHome(tester);

    expect(find.text(l10n.myUnit), findsNothing);
  });

  testWidgets('opens My profile from its tile; logging out moved there', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ProfileState.loaded(fresh));
    final l10n = await pumpHome(tester);
    expect(find.byTooltip(l10n.logout), findsNothing);

    await tester.tap(find.text(l10n.myProfile));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
  });
}
