import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/schedule_summary.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

WeeklyWindow _window(Weekday day, String start, String end) =>
    WeeklyWindow(day: day, start: start, end: end);

void main() {
  late AppLocalizations es;
  late AppLocalizations en;

  setUpAll(() async {
    es = await AppLocalizations.delegate.load(const Locale('es'));
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  final weekdays = [
    for (final day in [
      Weekday.monday,
      Weekday.tuesday,
      Weekday.wednesday,
      Weekday.thursday,
      Weekday.friday,
    ])
      _window(day, '08:00', '14:00'),
  ];

  test('a range of days, hours without the leading zero', () {
    expect(scheduleSummary(es, weekdays), 'Lun–Vie 8:00–14:00');
    expect(scheduleSummary(en, weekdays), 'Mon–Fri 8:00–14:00');
  });

  test('several groups, one after another', () {
    expect(
      scheduleSummary(es, [
        ...weekdays,
        _window(Weekday.saturday, '09:00', '12:00'),
      ]),
      'Lun–Vie 8:00–14:00 · Sáb 9:00–12:00',
    );
  });

  test('until the end of the day', () {
    expect(
      scheduleSummary(es, [_window(Weekday.sunday, '18:00', '24:00')]),
      'Dom 18:00–24:00',
    );
  });

  test('a single group as its days and its hours, for the edit screen', () {
    const group = ScheduleGroup(
      from: Weekday.monday,
      to: Weekday.friday,
      start: '08:00',
      end: '14:00',
    );

    expect(groupDays(es, group), 'Lun – Vie');
    expect(groupHours(group), '8:00 – 14:00');
  });
}
