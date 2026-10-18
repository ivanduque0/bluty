import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/auth/presentation/login/login_cubit.dart';
import 'package:bluty/features/auth/presentation/login/login_page.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoginCubit extends MockCubit<LoginState> implements LoginCubit;

class _MockSessionCubit extends MockCubit<SessionState> implements SessionCubit;

void main() {
  late _MockLoginCubit login;
  late _MockSessionCubit session;

  setUp(() {
    login = _MockLoginCubit();
    session = _MockSessionCubit();
    when(() => login.submit(any())).thenAnswer((_) async {});
    when(() => session.state).thenReturn(const SessionState.unauthenticated());
    getIt.registerFactory<LoginCubit>(() => login);
  });

  tearDown(getIt.reset);

  Future<void> pumpLogin(WidgetTester tester) => tester.pumpWidget(
    BlocProvider<SessionCubit>.value(
      value: session,
      child: const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginPage(),
      ),
    ),
  );

  testWidgets('sends the typed phone with the Venezuelan code', (tester) async {
    when(() => login.state).thenReturn(const LoginState.idle());
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextField), '412 123 4567');
    await tester.tap(find.byType(FilledButton));

    verify(() => login.submit('+584121234567')).called(1);
  });

  testWidgets('drops the 0 a Venezuelan number starts with', (tester) async {
    when(() => login.state).thenReturn(const LoginState.idle());
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextField), '0412-123-4567');
    await tester.tap(find.byType(FilledButton));

    verify(() => login.submit('+584121234567')).called(1);
  });

  testWidgets('sends the code of the country picked', (tester) async {
    when(() => login.state).thenReturn(const LoginState.idle());
    await pumpLogin(tester);

    await tester.tap(find.text('+58'));
    await tester.pumpAndSettle();
    // The picker's search box.
    await tester.enterText(find.byType(TextField).last, 'Colombia');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colombia').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '300 123 4567');
    await tester.tap(find.byType(FilledButton));

    expect(find.text('+57'), findsOneWidget);
    verify(() => login.submit('+573001234567')).called(1);
  });

  testWidgets('explains a phone bound to another device', (tester) async {
    when(() => login.state)
        .thenReturn(const LoginState.failed(AuthFailure.deviceMismatch));
    await pumpLogin(tester);

    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    expect(find.text(l10n.loginErrorDeviceMismatch), findsOneWidget);
  });

  testWidgets('explains why the previous session ended', (tester) async {
    when(() => login.state).thenReturn(const LoginState.idle());
    when(() => session.state).thenReturn(
      const SessionState.unauthenticated(
        reason: SignedOutReason.deviceReleased,
      ),
    );
    await pumpLogin(tester);

    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    expect(find.text(l10n.signedOutDeviceReleased), findsOneWidget);
  });

  testWidgets(
    'shows a login error and why the session ended at the same time',
    (tester) async {
      when(() => login.state)
          .thenReturn(const LoginState.failed(AuthFailure.notRegistered));
      when(() => session.state).thenReturn(
        const SessionState.unauthenticated(reason: SignedOutReason.expired),
      );
      await pumpLogin(tester);

      final l10n = await AppLocalizations.delegate.load(const Locale('es'));
      expect(find.text(l10n.loginErrorNotRegistered), findsOneWidget);
      expect(find.text(l10n.signedOutExpired), findsOneWidget);
    },
  );

  testWidgets('says the account will be bound to this phone', (tester) async {
    when(() => login.state).thenReturn(const LoginState.idle());
    await pumpLogin(tester);

    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    expect(find.text(l10n.loginBindingInfo), findsOneWidget);
    expect(find.text(l10n.loginTagline), findsOneWidget);
  });

  testWidgets('tells the session about a successful login', (tester) async {
    whenListen(
      login,
      Stream.fromIterable([const LoginState.succeeded()]),
      initialState: const LoginState.idle(),
    );
    await pumpLogin(tester);
    await tester.pump();

    verify(() => session.loggedIn()).called(1);
  });

  testWidgets('disables the form while logging in', (tester) async {
    when(() => login.state).thenReturn(const LoginState.submitting());
    await pumpLogin(tester);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
