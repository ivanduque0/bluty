import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/home/presentation/profile_page.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockSessionCubit extends MockCubit<SessionState> implements SessionCubit;

void main() {
  late _MockProfileCubit cubit;
  late _MockSessionCubit session;

  setUp(() {
    cubit = _MockProfileCubit();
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
      BlocProvider<SessionCubit>.value(
        value: session,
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
