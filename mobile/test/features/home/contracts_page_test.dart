import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/contracts_page.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

void main() {
  late _MockProfileCubit cubit;

  final torres = profile.memberships.single;
  final chacao = torres.copyWith(
    id: 'm2',
    role: MemberRole.employee,
    unitLabel: 'Piso 5 · Of. 52',
    contractId: 'c2',
    contractName: 'Oficinas Chacao',
  );
  final altamira = torres.copyWith(
    id: 'm3',
    suspended: true,
    unitLabel: 'Casa 12',
    contractId: 'c3',
    contractName: 'Residencias Altamira',
  );
  final three = profile.copyWith(memberships: [torres, chacao, altamira]);

  setUp(() {
    cubit = _MockProfileCubit();
    when(() => cubit.watch()).thenReturn(null);
    when(() => cubit.choose(any())).thenAnswer((_) async => true);
    when(() => cubit.state).thenReturn(ProfileState.loaded(three));
    getIt.registerFactory<ProfileCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  /// Opened from a home placeholder, so choosing can go back to it.
  Future<AppLocalizations> pumpContracts(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            GoRoute(
              path: 'contracts',
              builder: (_, _) => const ContractsPage(),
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
    unawaited(router.push('/contracts'));
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('lists every contract with its unit and role, suspended ones '
      'marked', (tester) async {
    final l10n = await pumpContracts(tester);

    expect(find.text(l10n.myContracts), findsOneWidget);
    for (final name in [
      'Torres del Parque',
      'Oficinas Chacao',
      'Residencias Altamira',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Piso 5 · Of. 52'), findsOneWidget);
    expect(find.widgetWithText(StatusChip, l10n.roleEmployee), findsOneWidget);
    expect(find.widgetWithText(StatusChip, l10n.suspended), findsOneWidget);
    expect(find.text(l10n.contractsBluetoothHint), findsOneWidget);
  });

  testWidgets('marks the active one', (tester) async {
    await pumpContracts(tester);

    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('Torres del Parque'),
          matching: find.byType(Card),
        ),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('choosing one keeps it and goes back to Inicio', (tester) async {
    await pumpContracts(tester);

    await tester.tap(find.text('Oficinas Chacao'));
    await tester.pumpAndSettle();

    verify(() => cubit.choose('m2')).called(1);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('if it cannot be kept, says so and stays', (tester) async {
    when(() => cubit.choose(any())).thenAnswer((_) async => false);
    final l10n = await pumpContracts(tester);

    await tester.tap(find.text('Oficinas Chacao'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.contractChangeError), findsOneWidget);
    expect(find.byType(ContractsPage), findsOneWidget);
  });
}
