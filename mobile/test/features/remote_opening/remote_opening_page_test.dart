import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_page.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_open_channel_repository.dart';

class _MockCubit extends MockCubit<RemoteOpeningState>
    implements RemoteOpeningCubit;

const _request = RemoteOpeningRequest(
  gateId: 'g-car',
  gateName: 'Portón vehicular',
  membershipId: 'm1',
  contractName: 'Torres del Parque',
  direction: OpenDirection.entry,
);

void main() {
  late _MockCubit cubit;
  late FakeOpenChannelRepository channels;

  setUpAll(() => registerFallbackValue(_request));

  setUp(() {
    cubit = _MockCubit();
    when(
      () => cubit.start(any(), biometricReason: any(named: 'biometricReason')),
    ).thenAnswer((_) async {});
    when(cubit.retry).thenAnswer((_) async {});
    when(cubit.openAgain).thenAnswer((_) async {});
    getIt.registerFactory<RemoteOpeningCubit>(() => cubit);
    channels = FakeOpenChannelRepository(OpenChannel.internet);
    getIt.registerSingleton<OpenChannelRepository>(channels);
  });

  tearDown(getIt.reset);

  /// Shown over "home" at `/`, with "Abrir" at `/open`. Animations off: the
  /// waves never stop.
  Future<void> pumpPage(WidgetTester tester, RemoteOpeningState state) async {
    when(() => cubit.state).thenReturn(state);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            GoRoute(
              path: 'remote-opening',
              builder: (_, _) => const RemoteOpeningPage(request: _request),
            ),
          ],
        ),
        GoRoute(path: '/open', builder: (_, _) => const Text('open')),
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
    unawaited(router.push<void>('/remote-opening'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts the opening with the reason for the fingerprint', (
    tester,
  ) async {
    await pumpPage(tester, const RemoteOpeningState.checking());

    verify(
      () => cubit.start(
        _request,
        biometricReason: 'Confirma que eres tú para abrir',
      ),
    ).called(1);
  });

  testWidgets('waiting: "Abriendo…", the gate and the internet', (
    tester,
  ) async {
    await pumpPage(tester, const RemoteOpeningState.opening());

    expect(find.text('Abriendo…'), findsOneWidget);
    expect(
      find.text(
        'Esperando la respuesta del portón. Puede tardar unos segundos.',
      ),
      findsOneWidget,
    );
    expect(find.text('Portón vehicular'), findsOneWidget);
    expect(find.text('Entrada · Por internet'), findsOneWidget);
  });

  testWidgets('opened, over the internet; "Listo" goes home', (tester) async {
    await pumpPage(
      tester,
      RemoteOpeningState.opened(at: DateTime(2026, 11, 2, 7, 5)),
    );

    expect(find.text('¡Puerta abierta!'), findsOneWidget);
    expect(find.textContaining('Torres del Parque · hoy 7:05'), findsOneWidget);
    expect(find.text('Abierto por internet'), findsOneWidget);

    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  group("denied, with the backend's reason", () {
    const texts = {
      RemoteDenialReason.gateNotInContract:
          'Esta puerta ya no es de tu contrato.',
      RemoteDenialReason.membershipDeleted:
          'Tu acceso a este edificio fue eliminado.',
      RemoteDenialReason.membershipSuspended:
          'Tu acceso está suspendido. Para reactivarlo, habla con la '
          'administración del edificio.',
      RemoteDenialReason.membershipNotYetValid:
          'Tu acceso todavía no ha comenzado.',
      RemoteDenialReason.membershipExpired:
          'Tu acceso venció. Habla con la administración del edificio.',
      RemoteDenialReason.invalidChannel:
          'Esta puerta no se puede abrir por internet.',
      RemoteDenialReason.serviceRestricted:
          'Tu acceso no permite abrir por internet.',
      RemoteDenialReason.gateRestricted:
          'Esta puerta está restringida para ti en este momento.',
      RemoteDenialReason.invalidRole: 'Actualiza la app para abrir',
      RemoteDenialReason.invalidScheduleMode: 'Actualiza la app para abrir',
      RemoteDenialReason.outsideSchedule:
          'Estás fuera de tu horario para esta puerta.',
      RemoteDenialReason.unknown:
          'Las reglas del edificio no lo permiten en este momento.',
    };

    for (final reason in RemoteDenialReason.values) {
      testWidgets(reason.name, (tester) async {
        await pumpPage(tester, RemoteOpeningState.denied(reason));

        expect(find.text(texts[reason]!), findsOneWidget);
        // Denied isn't retried: the rules said no.
        expect(find.text('Reintentar'), findsNothing);
        expect(find.text('Intentar de nuevo'), findsNothing);
      });
    }
  });

  group('failed', () {
    testWidgets('controller offline: suggests Bluetooth, and switches to it', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const RemoteOpeningState.failed(RemoteFailureReason.controllerOffline),
      );

      expect(find.text('El portón no está conectado'), findsOneWidget);
      expect(
        find.text(
          'Su controlador no está en línea ahora. Si estás cerca del portón, '
          'ábrelo por Bluetooth.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Abrir por Bluetooth'));
      await tester.pumpAndSettle();

      expect(channels.channel, OpenChannel.bluetooth);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('controller timeout: the gate may have opened', (tester) async {
      await pumpPage(
        tester,
        const RemoteOpeningState.failed(RemoteFailureReason.controllerTimeout),
      );

      expect(
        find.text(
          'El portón no respondió a tiempo. Puede que se haya abierto igual: '
          'revisa antes de intentar de nuevo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Abrir por Bluetooth'), findsNothing);
    });

    const texts = {
      RemoteFailureReason.actuatorUnreachable:
          'El controlador no pudo comunicarse con el actuador de la puerta. '
          'Inténtalo de nuevo o avisa a la administración.',
      RemoteFailureReason.actuatorRejected:
          'El actuador de la puerta rechazó la apertura. Inténtalo de nuevo o '
          'avisa a la administración.',
      RemoteFailureReason.unknown:
          'No pudimos confirmar qué pasó. Revisa el portón antes de intentar '
          'de nuevo.',
    };
    for (final MapEntry(key: reason, value: text) in texts.entries) {
      testWidgets(reason.name, (tester) async {
        await pumpPage(tester, RemoteOpeningState.failed(reason));

        expect(find.text('No se pudo abrir'), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('"Intentar de nuevo" is a new attempt', (tester) async {
      await pumpPage(
        tester,
        const RemoteOpeningState.failed(RemoteFailureReason.actuatorRejected),
      );

      await tester.tap(find.text('Intentar de nuevo'));
      await tester.pump();

      verify(cubit.openAgain).called(1);
      verifyNever(cubit.retry);
    });
  });

  group('the phone offline', () {
    testWidgets('"internet needed", with Bluetooth', (tester) async {
      await pumpPage(tester, const RemoteOpeningState.offline());

      expect(find.text('Necesitas internet'), findsOneWidget);
      expect(find.text('Abrir por Bluetooth'), findsOneWidget);
    });

    testWidgets('"Reintentar" sends the same attempt again', (tester) async {
      await pumpPage(tester, const RemoteOpeningState.offline());

      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      verify(cubit.retry).called(1);
      verifyNever(cubit.openAgain);
    });
  });

  group('the request refused', () {
    const cases = {
      RemoteOpeningFailure.membershipNotFound: (
        'Este acceso ya no es tuyo. Actualiza tus datos.',
        null,
      ),
      RemoteOpeningFailure.gateNotFound: (
        'Esta puerta ya no existe en tu contrato. Actualiza tus datos.',
        null,
      ),
      RemoteOpeningFailure.deviceMismatch: (
        'Tu cuenta ahora está vinculada a otro teléfono. Vuelve a iniciar '
            'sesión en este para usarlo.',
        null,
      ),
      RemoteOpeningFailure.eventIdTaken: (
        'Algo salió mal con este intento. Inténtalo de nuevo.',
        'Intentar de nuevo',
      ),
      RemoteOpeningFailure.tooManyAttempts: (
        'Demasiados intentos en poco tiempo. Espera un minuto y reintenta.',
        'Reintentar',
      ),
      RemoteOpeningFailure.unexpected: (
        'Algo salió mal. Reintenta en un momento.',
        'Reintentar',
      ),
    };

    for (final MapEntry(key: failure, value: (text, button)) in cases.entries) {
      testWidgets(failure.name, (tester) async {
        await pumpPage(tester, RemoteOpeningState.error(failure));

        expect(find.text('No se pudo enviar la apertura'), findsOneWidget);
        expect(find.text(text), findsOneWidget);
        for (final label in ['Reintentar', 'Intentar de nuevo']) {
          expect(
            find.text(label),
            label == button ? findsOneWidget : findsNothing,
            reason: label,
          );
        }
      });
    }
  });

  testWidgets('the fingerprint not confirmed: back', (tester) async {
    whenListen(
      cubit,
      Stream.value(const RemoteOpeningState.cancelled()),
      initialState: const RemoteOpeningState.checking(),
    );
    await pumpPage(tester, const RemoteOpeningState.checking());

    expect(find.text('home'), findsOneWidget);
  });
}
