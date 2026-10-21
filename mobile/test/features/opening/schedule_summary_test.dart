import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/presentation/schedule_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

ScheduleRule _rule(int day, String start, String end) {
  int minutes(String time) {
    final [h, m] = time.split(':').map(int.parse).toList();
    return h * 60 + m;
  }

  return ScheduleRule(
    day: day,
    startMinute: minutes(start),
    endMinute: minutes(end),
  );
}

void main() {
  setUpAll(initializeDateFormatting);

  test('weekdays alike in one line, then Saturday (frame 13)', () {
    expect(
      summarizeSchedule([
        for (var day = DateTime.monday; day <= DateTime.friday; day++)
          _rule(day, '07:00', '19:00'),
        _rule(DateTime.saturday, '08:00', '13:00'),
      ], 'es'),
      [('Lunes a viernes', '7:00 – 19:00'), ('Sábado', '8:00 – 13:00')],
    );
  });

  test('two days alike: "y"; apart ones on their own', () {
    expect(
      summarizeSchedule([
        _rule(DateTime.monday, '09:00', '12:00'),
        _rule(DateTime.wednesday, '09:00', '12:00'),
        _rule(DateTime.saturday, '10:00', '14:00'),
        _rule(DateTime.sunday, '10:00', '14:00'),
      ], 'es'),
      [
        ('Lunes', '9:00 – 12:00'),
        ('Miércoles', '9:00 – 12:00'),
        ('Sábado y domingo', '10:00 – 14:00'),
      ],
    );
  });

  test('several windows a day, in order; until midnight is 24:00', () {
    expect(
      summarizeSchedule([
        _rule(DateTime.tuesday, '14:00', '24:00'),
        _rule(DateTime.tuesday, '06:30', '09:00'),
      ], 'es'),
      [('Martes', '6:30 – 9:00, 14:00 – 24:00')],
    );
  });

  test('in English', () {
    expect(
      summarizeSchedule([
        for (var day = DateTime.monday; day <= DateTime.friday; day++)
          _rule(day, '07:00', '19:00'),
      ], 'en'),
      [('Monday to Friday', '7:00 – 19:00')],
    );
  });

  test('no windows: nothing', () {
    expect(summarizeSchedule(const [], 'es'), isEmpty);
  });
}
