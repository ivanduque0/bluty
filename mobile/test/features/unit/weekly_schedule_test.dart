import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

WeeklyWindow _window(Weekday day, String start, String end) =>
    WeeklyWindow(day: day, start: start, end: end);

void main() {
  test('consecutive days with the same hours go together', () {
    final groups = groupSchedule([
      for (final day in [
        Weekday.monday,
        Weekday.tuesday,
        Weekday.wednesday,
        Weekday.thursday,
        Weekday.friday,
      ])
        _window(day, '08:00', '14:00'),
      _window(Weekday.saturday, '09:00', '12:00'),
    ]);

    expect(groups, [
      const ScheduleGroup(
        from: Weekday.monday,
        to: Weekday.friday,
        start: '08:00',
        end: '14:00',
      ),
      const ScheduleGroup(
        from: Weekday.saturday,
        to: Weekday.saturday,
        start: '09:00',
        end: '12:00',
      ),
    ]);
  });

  test('days apart, or with other hours, stay separate, in week order', () {
    final groups = groupSchedule([
      _window(Weekday.wednesday, '08:00', '14:00'),
      _window(Weekday.monday, '08:00', '14:00'),
      _window(Weekday.tuesday, '10:00', '14:00'),
    ]);

    expect(
      [for (final g in groups) (g.from, g.to, g.start)],
      [
        (Weekday.monday, Weekday.monday, '08:00'),
        (Weekday.tuesday, Weekday.tuesday, '10:00'),
        (Weekday.wednesday, Weekday.wednesday, '08:00'),
      ],
    );
  });

  test('two windows the same day are two groups', () {
    final groups = groupSchedule([
      _window(Weekday.monday, '14:00', '18:00'),
      _window(Weekday.monday, '08:00', '12:00'),
    ]);

    expect([for (final g in groups) g.start], ['08:00', '14:00']);
  });

  test('no windows, no groups', () {
    expect(groupSchedule([]), isEmpty);
  });
}
