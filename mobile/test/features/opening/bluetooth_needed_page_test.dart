import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/presentation/bluetooth_needed_page.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _why =
    'Bluty lo usa para hablar con la puerta, incluso sin internet. Solo busca '
    'dispositivos de tus edificios.';

void main() {
  late FakeBluetoothGateway bluetooth;
  late Object? popped;

  setUp(() {
    popped = 'not popped';
    bluetooth = FakeBluetoothGateway()..radioState = RadioState.off;
    getIt.registerFactory<BluetoothReadinessCubit>(
      () => BluetoothReadinessCubit(bluetooth),
    );
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpPage(
    WidgetTester tester, {
    OpenDirection direction = OpenDirection.entry,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('open'),
          routes: [
            GoRoute(
              path: 'bluetooth',
              builder: (_, _) => BluetoothNeededPage(direction: direction),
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
    unawaited(router.push<bool>('/bluetooth').then((value) => popped = value));
    await tester.pumpAndSettle();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('says why it needs Bluetooth, for the way chosen (frame 19)', (
    tester,
  ) async {
    await pumpPage(tester);

    for (final text in [
      'Entrar',
      'Por Bluetooth',
      'Activa el Bluetooth',
      _why,
      'Activar Bluetooth',
      'Abrir por internet',
      'Si negaste el permiso, el botón abre los ajustes del teléfono.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('leaving says "Salir"', (tester) async {
    await pumpPage(tester, direction: OpenDirection.exit);

    expect(find.text('Salir'), findsOneWidget);
  });

  testWidgets('"Activar Bluetooth" turns it on, and goes back ready', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Activar Bluetooth'));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
  });

  testWidgets('a permission denied twice opens the phone settings', (
    tester,
  ) async {
    bluetooth
      ..radioState = RadioState.denied
      ..grantsPermission = false;
    await pumpPage(tester);

    await tester.tap(find.text('Activar Bluetooth'));
    await tester.pumpAndSettle();
    expect(bluetooth.settingsOpened, 0);
    await tester.tap(find.text('Activar Bluetooth'));
    await tester.pumpAndSettle();

    expect(bluetooth.settingsOpened, 1);
    expect(popped, 'not popped');
  });

  testWidgets('already turned on (e.g. from the settings): goes back ready', (
    tester,
  ) async {
    bluetooth.radioState = RadioState.ready;
    await pumpPage(tester);

    expect(popped, isTrue);
  });

  testWidgets('"Abrir por internet" waits for stage 6', (tester) async {
    await pumpPage(tester);

    final internet = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Abrir por internet'),
    );
    expect(internet.onPressed, isNull);
  });

  testWidgets('a phone without Bluetooth LE says so', (tester) async {
    bluetooth.radioState = RadioState.unsupported;
    final l10n = await pumpPage(tester);

    expect(find.text(l10n.bluetoothUnsupported), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Activar Bluetooth'),
    );
    expect(button.onPressed, isNull);
  });
}
