import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/opening/presentation/bluetooth_needed_page.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
import 'package:bluty/features/opening/presentation/open_channel_cubit.dart';
import 'package:bluty/features/opening/presentation/open_page.dart';
import 'package:bluty/features/opening/presentation/scan_cubit.dart';
import 'package:bluty/features/opening/presentation/scan_page.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_cubit.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_page.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_open_channel_repository.dart';
import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockOpening extends Mock implements OpeningRepository;

class _MockSync extends Mock implements SyncRepository;

class _MockProfiles extends Mock implements ProfileRepository;

class _Simulation implements BluetoothSimulation {
  _Simulation({required this.available});

  @override
  final bool available;
  final changes = StreamController<bool>.broadcast();
  bool on = false;

  @override
  Future<bool> enabled() async => on;

  @override
  Stream<bool> watch() async* {
    yield on;
    yield* changes.stream;
  }

  @override
  Future<void> setEnabled({required bool on}) async {
    this.on = on;
    changes.add(on);
  }
}

void main() {
  late _MockProfileCubit cubit;
  late FakeBluetoothGateway bluetooth;
  late _Simulation simulation;
  late FakeOpenChannelRepository channels;

  /// Synced [ago], valid 7 days.
  ProfileState syncedAgo(Duration ago) => ProfileState.loaded(
    profile.copyWith(
      validity: SyncValidity(
        syncedAt: DateTime.now().subtract(ago),
        validityDays: 7,
      ),
    ),
  );

  setUp(() {
    cubit = _MockProfileCubit();
    when(() => cubit.watch()).thenReturn(null);
    when(cubit.refresh).thenAnswer((_) async => true);
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(hours: 1)));
    getIt.registerFactory<ProfileCubit>(() => cubit);
    bluetooth = FakeBluetoothGateway();
    getIt.registerFactory<BluetoothReadinessCubit>(
      () => BluetoothReadinessCubit(bluetooth),
    );
    final opening = _MockOpening();
    final sync = _MockSync();
    when(opening.memberships).thenAnswer((_) async => []);
    when(opening.controllers).thenAnswer((_) async => []);
    when(sync.validity).thenAnswer((_) async => null);
    getIt.registerFactory<ScanCubit>(() => ScanCubit(bluetooth, opening, sync));
    simulation = _Simulation(available: false);
    getIt.registerFactory<BluetoothSimulation>(() => simulation);
    channels = FakeOpenChannelRepository();
    getIt.registerFactory<OpenChannelCubit>(() => OpenChannelCubit(channels));
    final profiles = _MockProfiles();
    when(profiles.watchProfile).thenAnswer((_) => Stream.value(profile));
    getIt.registerFactory<RemoteGatesCubit>(
      () => RemoteGatesCubit(opening, profiles),
    );
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpOpen(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OpenPage(),
      ),
    );
    await tester.pump();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('says where: the active contract and unit', (tester) async {
    await pumpOpen(tester);

    expect(find.text('Abrir'), findsOneWidget);
    expect(find.text('Torres del Parque · Apto 301'), findsOneWidget);
  });

  SegmentedButton<OpenChannel> selector(WidgetTester tester) =>
      tester.widget<SegmentedButton<OpenChannel>>(
        find.byType(SegmentedButton<OpenChannel>),
      );

  testWidgets('Bluetooth chosen at first; both ways can be chosen', (
    tester,
  ) async {
    await pumpOpen(tester);

    expect(selector(tester).selected, {OpenChannel.bluetooth});
    expect(selector(tester).segments.every((s) => s.enabled), isTrue);
  });

  testWidgets('"Internet" chosen: kept on the phone, the cards say so', (
    tester,
  ) async {
    await pumpOpen(tester);

    await tester.tap(find.text('Internet'));
    await tester.pump();
    await tester.pump();

    expect(channels.channel, OpenChannel.internet);
    expect(selector(tester).selected, {OpenChannel.internet});
    expect(find.text('Elige la puerta a abrir'), findsNWidgets(2));
    expect(find.text('Busca los accesos cercanos'), findsNothing);
  });

  testWidgets('the choice kept from before is the one shown', (tester) async {
    channels.channel = OpenChannel.internet;
    await pumpOpen(tester);
    await tester.pump();

    expect(selector(tester).selected, {OpenChannel.internet});
  });

  testWidgets('internet with the data expired: the warning, and the cards '
      'still work (the backend decides)', (tester) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 8)));
    channels.channel = OpenChannel.internet;
    final l10n = await pumpOpen(tester);
    await tester.pump();

    expect(find.text(l10n.dataExpiredTitle), findsOneWidget);
    expect(find.text(l10n.openUnavailable), findsNothing);
    expect(find.text('Elige la puerta a abrir'), findsNWidgets(2));
  });

  testWidgets('"Entrar" and "Salir", to find the accesses nearby', (
    tester,
  ) async {
    final l10n = await pumpOpen(tester);

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Salir'), findsOneWidget);
    expect(find.text('Busca los accesos cercanos'), findsNWidgets(2));
    expect(find.text(l10n.openUnavailable), findsNothing);
  });

  group('the simulated controllers switch', () {
    testWidgets('dev: off at first; on, kept', (tester) async {
      simulation = _Simulation(available: true);
      await pumpOpen(tester);

      expect(find.text('Simular controladores'), findsOneWidget);
      expect(
        find.text('Solo en dev: abre sin un controlador real'),
        findsOneWidget,
      );
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      // Under the title, above the Bluetooth / Internet choice.
      final top = tester.getTopLeft(find.text('Simular controladores')).dy;
      expect(top, greaterThan(tester.getTopLeft(find.text('Abrir').first).dy));
      expect(top, lessThan(tester.getTopLeft(find.text('Bluetooth')).dy));

      await tester.tap(find.byType(Switch));
      await tester.pump();

      expect(simulation.on, isTrue);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });

    testWidgets('staging and prod: not there', (tester) async {
      await pumpOpen(tester);

      expect(find.text('Simular controladores'), findsNothing);
      expect(find.byType(Switch), findsNothing);
    });
  });

  testWidgets('3 days or less: the warning first of all, cards still usable', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 5)));
    final l10n = await pumpOpen(tester);

    expect(find.text(l10n.updateNow), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.dataExpiring(1))).dy,
      lessThan(tester.getTopLeft(find.text('Entrar')).dy),
    );
    expect(find.text(l10n.openUnavailable), findsNothing);
  });

  testWidgets('expired: the warning, and nothing to open until it updates', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 8)));
    final l10n = await pumpOpen(tester);

    expect(find.text(l10n.dataExpiredTitle), findsOneWidget);
    expect(find.text('No disponible sin actualizar'), findsNWidgets(2));
    expect(find.text('Busca los accesos cercanos'), findsNothing);
  });

  testWidgets('"Actualizar ahora" syncs', (tester) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 8)));
    final l10n = await pumpOpen(tester);

    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();

    verify(cubit.refresh).called(1);
  });

  group('"Entrar" / "Salir" check the Bluetooth first', () {
    /// "Abrir" in the app's routes, so the screens it opens are the app's.
    late GoRouter router;

    Future<void> pumpRoutes(WidgetTester tester) async {
      router = GoRouter(
        routes: $appRoutes,
        initialLocation: const OpenRoute().location,
      );
      await tester.pumpWidget(
        MaterialApp.router(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          // Navigation only: "Activa el Bluetooth" animates for ever.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('off: "Activa el Bluetooth", for the way chosen', (
      tester,
    ) async {
      bluetooth.radioState = RadioState.off;
      await pumpRoutes(tester);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();

      expect(find.byType(BluetoothNeededPage), findsOneWidget);
      expect(find.text('Salir'), findsOneWidget);
    });

    testWidgets('turned on there: the search goes on', (tester) async {
      bluetooth.radioState = RadioState.off;
      await pumpRoutes(tester);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Activar Bluetooth'));
      await tester.pumpAndSettle();

      expect(find.byType(BluetoothNeededPage), findsNothing);
      expect(find.byType(ScanPage), findsOneWidget);
      expect(find.text('Salir'), findsOneWidget);
    });

    testWidgets('two quick taps open it once', (tester) async {
      bluetooth.radioState = RadioState.off;
      await pumpRoutes(tester);

      await tester.tap(find.text('Entrar'));
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();

      expect(find.byType(BluetoothNeededPage), findsNothing);
    });

    testWidgets('ready: straight to the search', (tester) async {
      await pumpRoutes(tester);

      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.byType(BluetoothNeededPage), findsNothing);
      expect(find.byType(ScanPage), findsOneWidget);
    });

    testWidgets('back from an opening by "Listo" / "Volver al inicio" (a go, '
        'not a pop): the cards work again', (tester) async {
      await pumpRoutes(tester);
      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(find.byType(ScanPage), findsOneWidget);

      router.go(const OpenRoute().location);
      await tester.pumpAndSettle();
      expect(find.byType(ScanPage), findsNothing);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(find.byType(ScanPage), findsOneWidget);
    });

    testWidgets("internet: the contract's gates, never the Bluetooth", (
      tester,
    ) async {
      channels.channel = OpenChannel.internet;
      bluetooth.radioState = RadioState.off;
      await pumpRoutes(tester);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();

      expect(find.byType(RemoteGatesPage), findsOneWidget);
      expect(find.byType(BluetoothNeededPage), findsNothing);
      expect(find.byType(ScanPage), findsNothing);
      expect(find.text('Por internet'), findsOneWidget);
    });

    testWidgets('expired: the cards do nothing', (tester) async {
      when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 8)));
      bluetooth.radioState = RadioState.off;
      await pumpRoutes(tester);

      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.byType(BluetoothNeededPage), findsNothing);
      expect(find.byType(ScanPage), findsNothing);
    });
  });
}
