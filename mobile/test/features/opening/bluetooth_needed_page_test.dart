import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';
import 'package:bluty/features/opening/presentation/bluetooth_needed_page.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
import 'package:bluty/features/opening/presentation/waves.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_open_channel_repository.dart';

const _why =
    'Bluty lo usa para hablar con la puerta, incluso sin internet. Solo busca '
    'dispositivos de tus edificios.';

void main() {
  late FakeBluetoothGateway bluetooth;
  late Object? popped;
  late FakeOpenChannelRepository channels;

  setUp(() {
    popped = 'not popped';
    bluetooth = FakeBluetoothGateway()..radioState = RadioState.off;
    getIt.registerFactory<BluetoothReadinessCubit>(
      () => BluetoothReadinessCubit(bluetooth),
    );
    channels = FakeOpenChannelRepository();
    getIt.registerSingleton<OpenChannelRepository>(channels);
  });

  tearDown(getIt.reset);

  /// The wave never stops, so it's off ("reduce motion") unless [animate]:
  /// then it can't wait for the screen to settle.
  Future<AppLocalizations> pumpPage(
    WidgetTester tester, {
    OpenDirection direction = OpenDirection.entry,
    bool animate = false,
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: !animate),
          child: child!,
        ),
      ),
    );
    unawaited(router.push<bool>('/bluetooth').then((value) => popped = value));
    if (animate) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    } else {
      await tester.pumpAndSettle();
    }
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

  testWidgets('the Bluetooth icon in two still rings, as in the design', (
    tester,
  ) async {
    await pumpPage(tester);

    final outer = find.byKey(const ValueKey('bluetooth-ring-outer'));
    final inner = find.byKey(const ValueKey('bluetooth-ring-inner'));
    expect(tester.getSize(outer), const Size.square(180));
    expect(tester.getSize(inner), const Size.square(110));
    expect(tester.getCenter(inner), tester.getCenter(outer));
    expect(
      find.descendant(
        of: inner,
        matching: find.byIcon(Icons.bluetooth_rounded),
      ),
      findsOneWidget,
    );
  });

  WavesPainter? wave(WidgetTester tester) {
    for (final paint in tester.widgetList<CustomPaint>(
      find.byType(CustomPaint),
    )) {
      if (paint.painter case final WavesPainter waves) return waves;
    }
    return null;
  }

  testWidgets('the icon in its circle, and one ring slowly growing out of it '
      'and fading', (tester) async {
    await pumpPage(tester, animate: true);

    final before = wave(tester)!;
    await tester.pump(const Duration(seconds: 1));
    final after = wave(tester)!;

    expect(before.count, 1);
    expect(before.from, 55);
    // The symbol sits higher: the ring, at its widest, never reaches the
    // title.
    final ring = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is WavesPainter,
    );
    expect(tester.getSize(ring), const Size.square(240));
    expect(
      tester.getRect(ring).bottom,
      lessThan(tester.getTopLeft(find.text('Activa el Bluetooth')).dy),
    );
    expect(before.opacity, 0.38);
    // A cycle every 4 seconds: a quarter of one per second.
    expect((after.progress - before.progress) % 1, closeTo(0.25, 0.01));
    expect(tester.binding.hasScheduledFrame, isTrue);
    // The icon's circle stays; no still ring around it, the wave is the one.
    final inner = find.byKey(const ValueKey('bluetooth-ring-inner'));
    expect(tester.getSize(inner), const Size.square(110));
    expect(
      find.descendant(
        of: inner,
        matching: find.byIcon(Icons.bluetooth_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('bluetooth-ring-outer')), findsNothing);
  });

  testWidgets('with "reduce motion" on the phone: still', (tester) async {
    await pumpPage(tester);

    expect(wave(tester), isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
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

  testWidgets('"Abrir por internet": back to "Abrir", set to the internet', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Abrir por internet'));
    await tester.pumpAndSettle();

    expect(channels.channel, OpenChannel.internet);
    expect(find.byType(BluetoothNeededPage), findsNothing);
    // Not "ready": "Abrir" doesn't go on to the Bluetooth search.
    expect(popped, isNot(isTrue));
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
