import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/home/presentation/home_page.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/home/presentation/profile_page.dart';
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart';
import 'package:bluty/features/opening/presentation/open_channel_cubit.dart';
import 'package:bluty/features/opening/presentation/open_page.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/presentation/appearance_cubit.dart';
import 'package:bluty/features/settings/presentation/biometric_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fake_open_channel_repository.dart';
import '../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockAppearanceCubit extends MockCubit<AppAppearance>
    implements AppearanceCubit;

class _MockBiometricCubit extends MockCubit<BiometricState>
    implements BiometricCubit;

class _MockSimulation extends Mock implements BluetoothSimulation;

void main() {
  late GoRouter router;

  setUp(() {
    final cubit = _MockProfileCubit();
    when(cubit.watch).thenReturn(null);
    when(() => cubit.state).thenReturn(ProfileState.loaded(profile));
    getIt.registerFactory<ProfileCubit>(() => cubit);
    final biometrics = _MockBiometricCubit();
    when(biometrics.load).thenAnswer((_) async {});
    when(biometrics.refreshAvailability).thenAnswer((_) async {});
    when(() => biometrics.state).thenReturn(const BiometricState());
    getIt.registerFactory<BiometricCubit>(() => biometrics);
    final simulation = _MockSimulation();
    when(() => simulation.available).thenReturn(false);
    getIt.registerFactory<BluetoothSimulation>(() => simulation);
    getIt.registerFactory<OpenChannelCubit>(
      () => OpenChannelCubit(FakeOpenChannelRepository()),
    );
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpApp(WidgetTester tester) async {
    final appearance = _MockAppearanceCubit();
    when(() => appearance.state).thenReturn(AppAppearance.system);
    router = GoRouter(routes: $appRoutes);
    await tester.pumpWidget(
      BlocProvider<AppearanceCubit>.value(
        value: appearance,
        child: MaterialApp.router(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('starts on Inicio, with the tabs "Inicio" and "Abrir"', (
    tester,
  ) async {
    final l10n = await pumpApp(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(tab(l10n.tabHome), findsOneWidget);
    expect(tab(l10n.tabOpen), findsOneWidget);
  });

  testWidgets('"Abrir" opens its tab, and "Inicio" comes back', (tester) async {
    final l10n = await pumpApp(tester);

    await tester.tap(tab(l10n.tabOpen));
    await tester.pumpAndSettle();
    expect(find.byType(OpenPage), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/open');

    await tester.tap(tab(l10n.tabHome));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a screen opened from a tab covers the tab bar, at the same '
      'address as before', (tester) async {
    final l10n = await pumpApp(tester);

    await tester.tap(find.text(l10n.myProfile));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(const ProfileRoute().location, '/profile');
  });
}
