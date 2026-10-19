import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/weekly_schedule_editor.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<WeeklyWindow> changed;

  Future<AppLocalizations> pumpEditor(
    WidgetTester tester,
    List<WeeklyWindow> windows,
  ) async {
    changed = windows;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WeeklyScheduleEditor(
            windows: windows,
            onChanged: (value) => changed = value,
          ),
        ),
      ),
    );
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  final weekdays = [
    for (final day in [
      Weekday.monday,
      Weekday.tuesday,
      Weekday.wednesday,
      Weekday.thursday,
      Weekday.friday,
    ])
      WeeklyWindow(day: day, start: '08:00', end: '14:00'),
  ];

  testWidgets('shows the windows grouped by days, as in the design', (
    tester,
  ) async {
    final l10n = await pumpEditor(tester, [
      ...weekdays,
      const WeeklyWindow(day: Weekday.saturday, start: '09:00', end: '12:00'),
    ]);

    expect(find.text('Lun – Vie'), findsOneWidget);
    expect(find.text('8:00 – 14:00'), findsOneWidget);
    expect(find.text(l10n.weekdaySat), findsOneWidget);
    expect(find.text('9:00 – 12:00'), findsOneWidget);
  });

  testWidgets('removing a group removes all its days', (tester) async {
    final l10n = await pumpEditor(tester, [
      ...weekdays,
      const WeeklyWindow(day: Weekday.saturday, start: '09:00', end: '12:00'),
    ]);

    await tester.tap(find.byTooltip(l10n.removeWindow).first);

    expect(changed, [
      const WeeklyWindow(day: Weekday.saturday, start: '09:00', end: '12:00'),
    ]);
  });

  testWidgets('adds hours for the chosen days', (tester) async {
    final l10n = await pumpEditor(tester, []);

    await tester.tap(find.text(l10n.addScheduleWindow));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.weekdaySat));
    await tester.tap(find.text(l10n.weekdaySun));
    await tester.pump();
    // The default hours: 8:00 to 17:00.
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(changed, const [
      WeeklyWindow(day: Weekday.saturday, start: '08:00', end: '17:00'),
      WeeklyWindow(day: Weekday.sunday, start: '08:00', end: '17:00'),
    ]);
  });

  testWidgets('needs at least one day', (tester) async {
    final l10n = await pumpEditor(tester, []);

    await tester.tap(find.text(l10n.addScheduleWindow));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(find.text(l10n.scheduleNoDays), findsOneWidget);
    expect(changed, isEmpty);
  });
}
