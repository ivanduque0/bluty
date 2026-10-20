import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/home/presentation/profile_page.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/app_language.dart';
import 'package:bluty/features/settings/presentation/appearance_cubit.dart';
import 'package:bluty/features/settings/presentation/biometric_cubit.dart';
import 'package:bluty/features/settings/presentation/language_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockSessionCubit extends MockCubit<SessionState> implements SessionCubit;

class _MockLanguageCubit extends MockCubit<AppLanguage?>
    implements LanguageCubit;

class _MockAppearanceCubit extends MockCubit<AppAppearance>
    implements AppearanceCubit;

class _MockBiometricCubit extends MockCubit<BiometricState>
    implements BiometricCubit;

void main() {
  late _MockProfileCubit cubit;
  late _MockSessionCubit session;
  late _MockLanguageCubit language;
  late _MockAppearanceCubit appearance;
  late _MockBiometricCubit biometrics;

  setUpAll(() {
    registerFallbackValue(AppLanguage.spanish);
    registerFallbackValue(AppAppearance.system);
  });

  setUp(() {
    cubit = _MockProfileCubit();
    language = _MockLanguageCubit();
    when(() => language.state).thenReturn(null);
    when(() => language.choose(any())).thenAnswer((_) async {});
    appearance = _MockAppearanceCubit();
    when(() => appearance.state).thenReturn(AppAppearance.system);
    when(() => appearance.choose(any())).thenAnswer((_) async {});
    biometrics = _MockBiometricCubit();
    when(() => biometrics.load()).thenAnswer((_) async {});
    when(() => biometrics.toggle(any())).thenAnswer((_) async {});
    when(() => biometrics.refreshAvailability()).thenAnswer((_) async {});
    when(() => biometrics.state)
        .thenReturn(const BiometricState(available: true, loaded: true));
    getIt.registerFactory<BiometricCubit>(() => biometrics);
    session = _MockSessionCubit();
    when(() => cubit.watch()).thenReturn(null);
    when(() => cubit.state).thenReturn(ProfileState.loaded(profile));
    when(() => session.logout()).thenAnswer((_) async {});
    when(() => session.state).thenReturn(const SessionState.authenticated());
    getIt.registerFactory<ProfileCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  /// Opened from a home placeholder, so going back has somewhere to go.
  Future<AppLocalizations> pumpProfile(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            GoRoute(path: 'profile', builder: (_, _) => const ProfilePage()),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>.value(value: session),
          BlocProvider<LanguageCubit>.value(value: language),
          BlocProvider<AppearanceCubit>.value(value: appearance),
        ],
        child: MaterialApp.router(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    unawaited(router.push('/profile'));
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('shows who is logged in', (tester) async {
    final l10n = await pumpProfile(tester);

    expect(find.text(l10n.myProfile), findsOneWidget);
    expect(find.text('MP'), findsOneWidget);
    expect(find.text('María Pérez'), findsOneWidget);
    expect(find.text('+58 412 123 4567'), findsOneWidget);
  });

  testWidgets('shows the bound phone and since when', (tester) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        profile.copyWith(
          // Midday UTC: the 1st in any time zone the test may run in.
          device: BoundDevice(
            name: 'Pixel 8',
            boundAt: DateTime.utc(2026, 10, 1, 12),
          ),
        ),
      ),
    );
    final l10n = await pumpProfile(tester);

    expect(find.text(l10n.boundPhone), findsOneWidget);
    expect(find.text('Pixel 8 · desde el 1 de octubre'), findsOneWidget);
  });

  testWidgets('a bound phone without a name says only since when', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      ProfileState.loaded(
        profile.copyWith(
          device: BoundDevice(
            name: null,
            boundAt: DateTime.utc(2026, 10, 1, 12),
          ),
        ),
      ),
    );
    await pumpProfile(tester);

    expect(find.text('Desde el 1 de octubre'), findsOneWidget);
  });

  testWidgets('hides the bound phone while it is not known', (tester) async {
    final l10n = await pumpProfile(tester);

    expect(find.text(l10n.boundPhone), findsNothing);
  });

  testWidgets("shows the app's language and lets the person change it", (
    tester,
  ) async {
    final l10n = await pumpProfile(tester);
    expect(find.text(l10n.language), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);

    await tester.tap(find.text(l10n.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    verify(() => language.choose(AppLanguage.english)).called(1);
  });

  testWidgets("shows the appearance (the phone's by default) and lets the "
      'person choose light or dark', (tester) async {
    final l10n = await pumpProfile(tester);
    expect(find.text('Apariencia'), findsOneWidget);
    expect(find.text('Sistema'), findsOneWidget);

    await tester.tap(find.text(l10n.appearance));
    await tester.pumpAndSettle();
    for (final option in ['Sistema', 'Claro', 'Oscuro']) {
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(option),
        ),
        findsOneWidget,
        reason: option,
      );
    }
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    verify(() => appearance.choose(AppAppearance.dark)).called(1);
  });

  testWidgets('choosing the appearance already in use changes nothing', (
    tester,
  ) async {
    when(() => appearance.state).thenReturn(AppAppearance.dark);
    final l10n = await pumpProfile(tester);
    expect(find.text('Oscuro'), findsOneWidget);

    await tester.tap(find.text(l10n.appearance));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Oscuro'),
      ),
    );
    await tester.pumpAndSettle();

    verifyNever(() => appearance.choose(any()));
  });

  testWidgets('switches the fingerprint / Face ID before opening', (
    tester,
  ) async {
    final l10n = await pumpProfile(tester);
    expect(find.text(l10n.biometrics), findsOneWidget);
    expect(find.text(l10n.biometricsSubtitle), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await tester.tap(find.byType(Switch));

    verify(() => biometrics.toggle(l10n.biometricsReason)).called(1);
  });

  testWidgets('shows it on when it is', (tester) async {
    when(() => biometrics.state).thenReturn(
      const BiometricState(available: true, enabled: true, loaded: true),
    );
    await pumpProfile(tester);

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('a phone that lost its fingerprint / face can still turn it '
      'off', (tester) async {
    when(() => biometrics.state)
        .thenReturn(const BiometricState(enabled: true, loaded: true));
    await pumpProfile(tester);

    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNotNull);
  });

  testWidgets('checks again when the app comes back (a fingerprint set up '
      'in the meantime)', (tester) async {
    await pumpProfile(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    verify(() => biometrics.refreshAvailability()).called(1);
  });

  testWidgets('a phone without fingerprint / face cannot turn it on', (
    tester,
  ) async {
    when(() => biometrics.state).thenReturn(const BiometricState(loaded: true));
    final l10n = await pumpProfile(tester);

    expect(find.text(l10n.biometricsUnavailable), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });

  testWidgets('logs out', (tester) async {
    final l10n = await pumpProfile(tester);

    await tester.tap(find.text(l10n.logout));

    verify(() => session.logout()).called(1);
  });

  testWidgets('goes back to Inicio', (tester) async {
    final l10n = await pumpProfile(tester);

    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });
}
