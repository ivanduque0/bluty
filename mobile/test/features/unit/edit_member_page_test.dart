import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/edit_member_cubit.dart';
import 'package:bluty/features/unit/presentation/edit_member_page.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockEditCubit extends MockCubit<EditMemberState>
    implements EditMemberCubit;

const _luisa = UnitMember(
  membershipId: 'm3',
  userId: 'u3',
  fullName: 'Luisa Rojas',
  phone: '+584243001122',
  role: MemberRole.employee,
  scheduled: true,
  schedule: [WeeklyWindow(day: Weekday.saturday, start: '09:00', end: '12:00')],
  suspended: false,
  suspendedByAdministration: false,
);

EditMemberState _state({
  UnitMember member = _luisa,
  MemberRestrictions restrictions = const MemberRestrictions(
    gates: {'gym': RestrictedBy.administration},
  ),
  EditMemberFailure? failure,
  bool changed = false,
  bool removed = false,
}) => EditMemberState(
  member: member,
  scheduled: member.scheduled,
  schedule: member.schedule,
  restrictionsStatus: RestrictionsStatus.loaded,
  restrictions: restrictions,
  failure: failure,
  changed: changed,
  removed: removed,
);

void main() {
  late _MockProfileCubit profileCubit;
  late _MockEditCubit cubit;
  late Object? popped;

  final withGates = profile.copyWith(
    memberships: [
      profile.memberships.single.copyWith(
        gates: const [
          ContractGate(id: 'garage', name: 'Garaje'),
          ContractGate(id: 'gym', name: 'Gimnasio'),
        ],
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(MemberRole.secondary);
    registerFallbackValue(OpeningService.bluetooth);
  });

  setUp(() {
    popped = 'not popped';
    profileCubit = _MockProfileCubit();
    cubit = _MockEditCubit();
    when(() => profileCubit.watch()).thenReturn(null);
    when(() => profileCubit.state).thenReturn(ProfileState.loaded(withGates));
    when(
      () => cubit.start(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenReturn(null);
    when(() => cubit.roleChanged(any())).thenAnswer((_) async {});
    when(() => cubit.setGateAllowed(any(), allowed: any(named: 'allowed')))
        .thenAnswer((_) async {});
    when(() => cubit.setServiceAllowed(any(), allowed: any(named: 'allowed')))
        .thenAnswer((_) async {});
    when(() => cubit.setSuspended(suspended: any(named: 'suspended')))
        .thenAnswer((_) async {});
    when(cubit.remove).thenAnswer((_) async {});
    when(() => cubit.state).thenReturn(_state());
    getIt
      ..registerFactory<ProfileCubit>(() => profileCubit)
      ..registerFactoryParam<EditMemberCubit, UnitMember, void>(
        (_, _) => cubit,
      );
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpEdit(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('unit'),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (_, _) => const EditMemberPage(
                contractId: 'c1',
                unitId: 'un1',
                member: _luisa,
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
    unawaited(router.push<bool>('/edit').then((value) => popped = value));
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('shows who it is and starts for their unit', (tester) async {
    await pumpEdit(tester);

    expect(find.text('Luisa Rojas'), findsOneWidget);
    expect(find.text('+58 424 300 1122 · Empleado'), findsOneWidget);
    verify(() => cubit.start(contractId: 'c1', unitId: 'un1')).called(1);
  });

  testWidgets('changes the role', (tester) async {
    final l10n = await pumpEdit(tester);

    await tester.tap(find.text(l10n.roleSecondary));

    verify(() => cubit.roleChanged(MemberRole.secondary)).called(1);
  });

  testWidgets('gates and ways of opening apart: a switch each; the '
      "administration's can't be changed", (tester) async {
    final l10n = await pumpEdit(tester);
    await tester.tap(find.text(l10n.memberAccesses));
    await tester.pumpAndSettle();

    expect(find.text('PUERTAS'), findsOneWidget);
    expect(find.text('FORMAS DE ABRIR'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Garaje')).dy,
      lessThan(tester.getTopLeft(find.text('FORMAS DE ABRIR')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Apertura por Bluetooth')).dy,
      greaterThan(tester.getTopLeft(find.text('FORMAS DE ABRIR')).dy),
    );

    expect(find.text(l10n.restrictedByAdministration), findsOneWidget);
    final gym = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Gimnasio'),
    );
    expect(gym.value, isFalse);
    expect(gym.onChanged, isNull);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Garaje'));
    verify(() => cubit.setGateAllowed('garage', allowed: false)).called(1);

    await tester.tap(find.widgetWithText(SwitchListTile, l10n.bleOpen));
    verify(
      () => cubit.setServiceAllowed(OpeningService.bluetooth, allowed: false),
    ).called(1);

    await tester.tap(find.widgetWithText(SwitchListTile, l10n.remoteOpen));
    verify(
      () => cubit.setServiceAllowed(OpeningService.internet, allowed: false),
    ).called(1);
  });

  testWidgets('what the administration restricted for the whole unit or '
      "contract is restricted for them too, and can't be changed", (
    tester,
  ) async {
    when(() => profileCubit.state).thenReturn(
      ProfileState.loaded(
        profile.copyWith(
          memberships: [
            profile.memberships.single.copyWith(
              gates: const [
                ContractGate(
                  id: 'pool',
                  name: 'Piscina',
                  restrictedForUnit: true,
                ),
              ],
              servicesRestrictedForUnit: const {
                OpeningService.bluetooth,
                OpeningService.internet,
              },
            ),
          ],
        ),
      ),
    );
    when(() => cubit.state)
        .thenReturn(_state(restrictions: const MemberRestrictions()));
    final l10n = await pumpEdit(tester);
    await tester.tap(find.text(l10n.memberAccesses));
    await tester.pumpAndSettle();

    expect(find.text(l10n.restrictedByAdministration), findsNWidgets(3));
    for (final title in ['Piscina', l10n.bleOpen, l10n.remoteOpen]) {
      final tile = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, title),
      );
      expect(tile.value, isFalse, reason: title);
      expect(tile.onChanged, isNull, reason: title);
    }
  });

  testWidgets('with the last window removed (unsaved), says the saved hours '
      'still apply', (tester) async {
    when(() => cubit.state).thenReturn(_state().copyWith(schedule: const []));
    final l10n = await pumpEdit(tester);
    await tester.tap(find.text(l10n.scheduleLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.scheduleEmptyKeepsSaved), findsOneWidget);
  });

  testWidgets('"Por horario" newly chosen just asks for a window', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      _state(member: _luisa.copyWith(scheduled: false, schedule: const []))
          .copyWith(scheduled: true),
    );
    final l10n = await pumpEdit(tester);
    await tester.tap(find.text(l10n.scheduleLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.scheduleEmpty), findsOneWidget);
  });

  testWidgets('suspends', (tester) async {
    final l10n = await pumpEdit(tester);

    await tester.tap(find.text(l10n.suspendUser));

    verify(() => cubit.setSuspended(suspended: true)).called(1);
  });

  testWidgets("can't reactivate who the administration suspended", (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      _state(
        member: _luisa.copyWith(
          suspended: true,
          suspendedByAdministration: true,
        ),
      ),
    );
    final l10n = await pumpEdit(tester);

    expect(find.text(l10n.suspendedByAdministration), findsOneWidget);
    final reactivate = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, l10n.reactivateUser),
    );
    expect(reactivate.onPressed, isNull);
  });

  testWidgets('removes only once confirmed', (tester) async {
    final l10n = await pumpEdit(tester);

    await tester.tap(find.text(l10n.removeUser));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    verifyNever(cubit.remove);

    await tester.tap(find.text(l10n.removeUser));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10n.removeUser));
    await tester.pumpAndSettle();
    verify(cubit.remove).called(1);
  });

  testWidgets('says why a change was refused', (tester) async {
    when(() => cubit.state)
        .thenReturn(_state(failure: EditMemberFailure.setByAdministration));
    final l10n = await pumpEdit(tester);

    expect(find.text(l10n.editSetByAdministration), findsOneWidget);
  });

  testWidgets('once removed, goes back so "Mi unidad" reloads', (tester) async {
    whenListen(
      cubit,
      Stream.value(_state(removed: true, changed: true)),
      initialState: _state(),
    );
    await pumpEdit(tester);

    expect(popped, isTrue);
  });

  testWidgets('going back says whether anything changed', (tester) async {
    when(() => cubit.state).thenReturn(_state(changed: true));
    final l10n = await pumpEdit(tester);

    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
  });
}
