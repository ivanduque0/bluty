import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/opening/presentation/scan_cubit.dart';
import 'package:bluty/features/opening/presentation/scan_page.dart';
import 'package:bluty/features/opening/presentation/waves.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

const _noneBody =
    'No encontramos controladores de tus contratos. Acércate a la entrada e '
    'inténtalo de nuevo.';

class _MockOpening extends Mock implements OpeningRepository;

class _MockSync extends Mock implements SyncRepository;

/// A scan that never ends on its own.
class _EndlessGateway extends FakeBluetoothGateway {
  final sightings = StreamController<SeenController>();

  @override
  Stream<SeenController> scan({required Duration timeout}) => sightings.stream;
}

OpeningMembership _membership({bool suspended = false}) => OpeningMembership(
  id: 'm1',
  contractId: 'torres',
  contractName: 'Torres del Parque',
  unitId: 'un-1',
  unitLabel: 'Apto 1',
  role: MemberRole.primary,
  suspended: suspended,
  scheduleMode: ScheduleMode.always,
  schedule: const [],
  timeZone: 'America/Bogota',
  gates: const {
    'g-car': GateAccess(name: 'Portón vehicular', allowed: true),
    'g-gym': GateAccess(
      name: 'Gimnasio',
      allowed: false,
      restrictedAt: RestrictionLevel.contract,
    ),
  },
  services: const {OpeningService.bluetooth: ServiceAccess(allowed: true)},
);

FakeController _controller(String bleName, {int rssi = -50}) => FakeController(
  deviceId: 'd-$bleName',
  bleName: bleName,
  secret: 'A' * 43,
  gateIds: const {},
  rssi: rssi,
);

void main() {
  late FakeBluetoothGateway bluetooth;
  late _MockOpening opening;
  late _MockSync sync;
  late Object? popped;

  setUpAll(loadTimeZones);

  setUp(() {
    popped = 'not popped';
    bluetooth = FakeBluetoothGateway();
    opening = _MockOpening();
    sync = _MockSync();
    when(opening.memberships).thenAnswer((_) async => [_membership()]);
    when(opening.controllers).thenAnswer(
      (_) async => const [
        KnownController(
          id: 'ctl-lobby',
          contractId: 'torres',
          name: 'Lobby principal',
          bleName: 'BLUTY-AAAAAAAAAAAA',
          gateIds: ['g-car'],
        ),
        KnownController(
          id: 'ctl-social',
          contractId: 'torres',
          name: 'Área social',
          bleName: 'BLUTY-BBBBBBBBBBBB',
          gateIds: ['g-gym'],
        ),
      ],
    );
    when(sync.validity).thenAnswer(
      (_) async => SyncValidity(
        syncedAt: DateTime.now().subtract(const Duration(hours: 1)),
        validityDays: 7,
      ),
    );
    getIt.registerFactory<ScanCubit>(() => ScanCubit(bluetooth, opening, sync));
  });

  tearDown(getIt.reset);

  /// [searching]: the waves never stop, so it can't wait for the screen
  /// to settle.
  Future<void> pumpPage(
    WidgetTester tester, {
    OpenDirection direction = OpenDirection.entry,
    bool searching = false,
    bool reduceMotion = false,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('open'),
          routes: [
            GoRoute(
              path: 'scan',
              builder: (_, _) => ScanPage(direction: direction),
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
      ),
    );
    unawaited(router.push<Object?>('/scan').then((value) => popped = value));
    if (searching) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    } else {
      await tester.pumpAndSettle();
    }
  }

  double? waves(WidgetTester tester) {
    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    for (final paint in paints) {
      if (paint.painter case final WavesPainter waves) {
        return waves.progress;
      }
    }
    return null;
  }

  testWidgets('searching, with "Cancelar" back to Abrir (frame 07)', (
    tester,
  ) async {
    final endless = _EndlessGateway();
    bluetooth = endless;
    await pumpPage(tester, searching: true);

    for (final text in [
      'Entrar',
      'Por Bluetooth',
      'Buscando accesos cercanos…',
      'Acércate a la entrada',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(popped, isNull);
    expect(endless.sightings.hasListener, isFalse);
  });

  testWidgets('searching: green waves spread out from the Bluetooth circle', (
    tester,
  ) async {
    bluetooth = _EndlessGateway();
    await pumpPage(tester, searching: true);

    final before = waves(tester);
    await tester.pump(const Duration(milliseconds: 600));
    final after = waves(tester);

    expect(before, isNotNull);
    expect(after, isNot(before));
    expect(tester.binding.hasScheduledFrame, isTrue);
    // The rings are the waves: nothing still behind them.
    expect(find.byKey(const ValueKey('still-rings')), findsNothing);
  });

  testWidgets('with "reduce motion" on the phone: still', (tester) async {
    bluetooth = _EndlessGateway();
    await pumpPage(tester, reduceMotion: true);

    expect(find.text('Buscando accesos cercanos…'), findsOneWidget);
    expect(waves(tester), isNull);
    expect(find.byKey(const ValueKey('still-rings')), findsOneWidget);
  });

  testWidgets('the controllers found, with the gates to open and the locked '
      'ones saying why (frame 08)', (tester) async {
    bluetooth.controllers.addAll([
      _controller('BLUTY-BBBBBBBBBBBB', rssi: -70),
      _controller('BLUTY-AAAAAAAAAAAA'),
    ]);
    await pumpPage(tester);

    for (final text in [
      'Entrar',
      '1 acceso cerca de ti',
      'Lobby principal',
      'Torres del Parque · señal fuerte',
      'Portón vehicular',
      'Entrada',
      'Abrir',
      'Área social',
      'Torres del Parque · señal media',
      'Gimnasio',
      'Restringido por el edificio',
      'Solo accesos de controladores detectados',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // Strongest first.
    expect(
      tester.getTopLeft(find.text('Lobby principal')).dy,
      lessThan(tester.getTopLeft(find.text('Área social')).dy),
    );
  });

  testWidgets('leaving: the gates say "Salida"', (tester) async {
    bluetooth.controllers.add(_controller('BLUTY-AAAAAAAAAAAA'));
    await pumpPage(tester, direction: OpenDirection.exit);

    expect(find.text('Salir'), findsOneWidget);
    expect(find.text('Salida'), findsOneWidget);
  });

  testWidgets('a suspended person sees why', (tester) async {
    when(opening.memberships)
        .thenAnswer((_) async => [_membership(suspended: true)]);
    bluetooth.controllers.add(_controller('BLUTY-AAAAAAAAAAAA'));
    await pumpPage(tester);

    expect(find.text('Ningún acceso disponible cerca'), findsOneWidget);
    expect(find.text('Acceso suspendido'), findsOneWidget);
    expect(find.text('Abrir'), findsNothing);
  });

  testWidgets('none nearby, and "Buscar de nuevo" searches again (frame 09)', (
    tester,
  ) async {
    final lobby = _controller('BLUTY-AAAAAAAAAAAA')..reachable = false;
    bluetooth.controllers.add(lobby);
    await pumpPage(tester);

    for (final text in [
      'No hay accesos cerca',
      _noneBody,
      'Abrir por internet',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    lobby.reachable = true;
    await tester.tap(find.text('Buscar de nuevo'));
    await tester.pumpAndSettle();

    expect(find.text('Lobby principal'), findsOneWidget);
  });
}
