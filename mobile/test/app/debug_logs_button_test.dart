import 'package:bluty/app/debug_logs_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool enabled,
    VoidCallback? onOpen,
  }) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => DebugLogsOverlay(
        enabled: enabled,
        onOpen: onOpen ?? () {},
        child: child!,
      ),
      home: const Scaffold(body: Text('screen')),
    ),
  );

  testWidgets('floats over every screen and opens the log viewer', (
    tester,
  ) async {
    var opened = 0;
    await pump(tester, enabled: true, onOpen: () => opened++);

    expect(find.text('screen'), findsOneWidget);
    await tester.tap(find.byType(DebugLogsButton));

    expect(opened, 1);
  });

  testWidgets('is not there in builds without debugging tools', (tester) async {
    await pump(tester, enabled: false);

    expect(find.text('screen'), findsOneWidget);
    expect(find.byType(DebugLogsButton), findsNothing);
  });
}
