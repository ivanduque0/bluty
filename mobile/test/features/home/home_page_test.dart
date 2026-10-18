import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/home_page.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => session.logout()).thenAnswer((_) async {});
    when(() => session.state).thenReturn(const SessionState.authenticated());
    getIt.registerFactory<ProfileCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<SessionCubit>.value(
        value: session,
        child: const MaterialApp(
          locale: Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomePage(),
        ),
      ),
    );
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('greets by first name with the initials', (tester) async {
    when(() => cubit.state).thenReturn(const ProfileState.loaded(profile));
    await pumpHome(tester);

    expect(find.text('María'), findsOneWidget);
    expect(find.text('MP'), findsOneWidget);
  });

  testWidgets('lists each unit with its contract and role', (tester) async {
    when(() => cubit.state).thenReturn(const ProfileState.loaded(profile));
    final l10n = await pumpHome(tester);

    expect(find.text('Torres del Parque'), findsOneWidget);
    expect(find.text('Apto 301 · ${l10n.rolePrimary}'), findsOneWidget);
    expect(find.byType(StatusChip), findsNothing);
  });

  testWidgets('marks a suspended membership', (tester) async {
    final suspended = profile.copyWith(
      memberships: <Membership>[
        profile.memberships.single.copyWith(suspended: true),
      ],
    );
    when(() => cubit.state).thenReturn(ProfileState.loaded(suspended));
    final l10n = await pumpHome(tester);

    expect(find.widgetWithText(StatusChip, l10n.suspended), findsOneWidget);
  });

  testWidgets('logs out from the header', (tester) async {
    when(() => cubit.state).thenReturn(const ProfileState.loaded(profile));
    final l10n = await pumpHome(tester);

    await tester.tap(find.byTooltip(l10n.logout));

    verify(() => session.logout()).called(1);
  });
}
