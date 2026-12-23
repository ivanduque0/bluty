import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/presentation/opening_cubit.dart';
import 'package:bluty/features/opening/presentation/opening_page.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/timezone.dart' as tz;

const _suspendedBody =
    'Tu acceso en Apto 301 está suspendido. Para reactivarlo, habla con la '
    'administración del edificio.';
const _restrictedBody =
    'La administración del edificio restringió esta puerta para tu unidad.';
const _whoCanChange =
    'Quién puede cambiarlo: la administración (si lo restringió el titular de '
    'tu unidad, él).';

class _MockOpeningCubit extends MockCubit<OpeningState> implements OpeningCubit;

const OpeningRequest _request = OpeningRequest(
  controllerId: 'ctl-lobby',
  deviceId: 'd-lobby',
  controllerName: 'Lobby principal',
  contractName: 'Torres del Parque',
  gateId: 'g-car',
  gateName: 'Portón vehicular',
  membershipId: 'm1',
  direction: OpenDirection.entry,
);

OpeningMembership _membership({
  List<ScheduleRule> schedule = const [],
  String timeZone = 'America/Bogota',
}) => OpeningMembership(
  id: 'm1',
  contractId: 'torres',
  contractName: 'Torres del Parque',
  unitId: 'un-1',
  unitLabel: 'Apto 301',
  role: MemberRole.secondary,
  suspended: false,
  scheduleMode: ScheduleMode.scheduled,
  schedule: schedule,
  timeZone: timeZone,
  gates: const {'g-car': GateAccess(name: 'Portón vehicular', allowed: true)},
  services: const {OpeningService.bluetooth: ServiceAccess(allowed: true)},
);

void main() {
  late _MockOpeningCubit cubit;

  setUpAll(loadTimeZones);

  setUp(() {
    cubit = _MockOpeningCubit();
    when(
      () => cubit.start(any(), biometricReason: any(named: 'biometricReason')),
    ).thenAnswer((_) async {});
    when(cubit.retry).thenAnswer((_) async {});
    getIt.registerFactory<OpeningCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  setUpAll(() => registerFallbackValue(_request));

  /// Shown over a "home" at `/`. Animations off: the waves never stop.
  Future<void> pumpPage(WidgetTester tester, OpeningState state) async {
    when(() => cubit.state).thenReturn(state);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            GoRoute(
              path: 'opening',
              builder: (_, _) => const OpeningPage(request: _request),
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
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    );
    unawaited(router.push<void>('/opening'));
    await tester.pumpAndSettle();
  }

  void expectTexts(List<String> texts) {
    for (final text in texts) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  }

  testWidgets('starts opening the gate chosen, asking for the fingerprint in '
      "the person's words", (tester) async {
    await pumpPage(tester, const OpeningState.checking());

    verify(
      () => cubit.start(
        _request,
        biometricReason: 'Confirma que eres tú para abrir',
      ),
    ).called(1);
  });

  testWidgets('connecting: the steps so far (frame 11)', (tester) async {
    await pumpPage(
      tester,
      const OpeningState.connecting(OpeningStep.connecting),
    );

    expectTexts([
      'Portón vehicular',
      'Entrada · Lobby principal',
      'Conectando…',
      'Mantén el teléfono cerca del portón',
      'Controlador encontrado',
      'Conectando por Bluetooth',
      'Verificando acceso',
      'Funciona sin internet',
    ]);
  });

  testWidgets('opened: "Listo" goes home (frame 12)', (tester) async {
    await pumpPage(
      tester,
      OpeningState.opened(at: DateTime(2026, 10, 20, 18, 42)),
    );

    expectTexts([
      '¡Puerta abierta!',
      'Torres del Parque · hoy 18:42',
      'Abierto por Bluetooth',
    ]);

    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  group('failed', () {
    for (final (failure, text) in [
      (
        OpeningFailure.notConnected,
        'No pudimos conectar con el controlador. Acércate al portón e '
            'inténtalo de nuevo.',
      ),
      (
        OpeningFailure.noAnswer,
        'El controlador no respondió. Puede que el portón se haya abierto '
            'igual: revisa antes de intentar de nuevo.',
      ),
      (
        OpeningFailure.rejected,
        'El controlador rechazó la apertura. Actualiza tus datos e '
            'inténtalo de nuevo.',
      ),
      (
        OpeningFailure.actuatorUnreachable,
        'El controlador no pudo comunicarse con el actuador de la puerta. '
            'Inténtalo de nuevo o avisa a la administración.',
      ),
      (
        OpeningFailure.actuatorRejected,
        'El actuador de la puerta rechazó la apertura. Inténtalo de nuevo o '
            'avisa a la administración.',
      ),
    ]) {
      testWidgets('${failure.name}: says why (frame 24)', (tester) async {
        await pumpPage(tester, OpeningState.failed(failure));

        expectTexts(['No se pudo abrir', text, 'Reintentar']);
      });
    }

    testWidgets('"Reintentar" tries again; "Volver al inicio" goes home', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const OpeningState.failed(OpeningFailure.notConnected),
      );

      await tester.tap(find.text('Reintentar'));
      verify(cubit.retry).called(1);

      await tester.tap(find.text('Volver al inicio'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('denied', () {
    testWidgets('suspended (frame 21)', (tester) async {
      await pumpPage(
        tester,
        OpeningState.denied(
          const AccessDenied(DenialReason.membershipSuspended),
          _membership(),
        ),
      );

      expectTexts([
        'Portón vehicular',
        'Entrada · Torres del Parque',
        'Acceso suspendido',
        _suspendedBody,
        'Volver al inicio',
      ]);
    });

    testWidgets('restricted for the unit, and who can change it (frame 22)', (
      tester,
    ) async {
      await pumpPage(
        tester,
        OpeningState.denied(
          const AccessDenied(
            DenialReason.gateRestricted,
            level: RestrictionLevel.unit,
          ),
          _membership(),
        ),
      );

      expectTexts(['Puerta restringida', _restrictedBody, _whoCanChange]);
    });

    testWidgets('outside the schedule: when next, and the schedule '
        '(frame 13)', (tester) async {
      await pumpPage(
        tester,
        OpeningState.denied(
          const AccessDenied(
            DenialReason.outsideSchedule,
            nextOpening: NextOpening(daysAhead: 1, minute: 7 * 60),
          ),
          _membership(
            schedule: [
              for (var day = DateTime.monday; day <= DateTime.friday; day++)
                ScheduleRule(day: day, startMinute: 420, endMinute: 1140),
              const ScheduleRule(
                day: DateTime.saturday,
                startMinute: 480,
                endMinute: 780,
              ),
            ],
          ),
        ),
      );

      expectTexts([
        'Fuera de tu horario',
        'Podrás abrir esta puerta de nuevo mañana a las 7:00.',
        'TU HORARIO',
        'Lunes a viernes',
        '7:00 – 19:00',
        'Sábado',
        '8:00 – 13:00',
      ]);
    });

    testWidgets("a few days away: the weekday, in the contract's days, even "
        'with its zone in other capitals', (tester) async {
      final today = tz.TZDateTime.now(tz.getLocation('America/Bogota'));
      final day = DateFormat.EEEE('es')
          .format(DateTime(today.year, today.month, today.day + 3));

      await pumpPage(
        tester,
        OpeningState.denied(
          const AccessDenied(
            DenialReason.outsideSchedule,
            nextOpening: NextOpening(daysAhead: 3, minute: 420),
          ),
          _membership(timeZone: 'america/bogota'),
        ),
      );

      expect(
        find.text('Podrás abrir esta puerta de nuevo el $day a las 7:00.'),
        findsOneWidget,
      );
    });

    testWidgets('anything else: why, in short', (tester) async {
      await pumpPage(
        tester,
        OpeningState.denied(
          const AccessDenied(DenialReason.syncExpired),
          _membership(),
        ),
      );

      expectTexts([
        'No puedes abrir esta puerta',
        'Actualiza tus datos para abrir',
      ]);
    });
  });

  group('on a small phone, nothing overflows', () {
    for (final (name, state) in [
      ('connecting', const OpeningState.connecting(OpeningStep.verifying)),
      ('opened', OpeningState.opened(at: DateTime(2026, 10, 20, 18, 42))),
      ('failed', const OpeningState.failed(OpeningFailure.noAnswer)),
      (
        'outside the schedule',
        OpeningState.denied(
          const AccessDenied(
            DenialReason.outsideSchedule,
            nextOpening: NextOpening(daysAhead: 1, minute: 420),
          ),
          _membership(
            schedule: [
              for (var day = DateTime.monday; day <= DateTime.friday; day++)
                ScheduleRule(day: day, startMinute: 420, endMinute: 1140),
              const ScheduleRule(
                day: DateTime.saturday,
                startMinute: 480,
                endMinute: 780,
              ),
            ],
          ),
        ),
      ),
    ]) {
      testWidgets(name, (tester) async {
        tester.view
          ..physicalSize = const Size(360, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await pumpPage(tester, state);

        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('the fingerprint not confirmed: back to the list', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable([const OpeningState.cancelled()]),
      initialState: const OpeningState.checking(),
    );
    await pumpPage(tester, const OpeningState.checking());

    expect(find.byType(OpeningPage), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });
}
