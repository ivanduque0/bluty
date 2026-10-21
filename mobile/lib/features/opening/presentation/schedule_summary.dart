import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:intl/intl.dart';

/// "TU HORARIO" (frame 13): one line per run of days in a row with the same
/// windows ("Lunes a viernes", "7:00 – 19:00"); days apart stay apart.
List<(String days, String hours)> summarizeSchedule(
  List<ScheduleRule> schedule,
  String locale,
) {
  String hours(int day) {
    final windows = [
      for (final rule in schedule)
        if (rule.day == day) rule,
    ]..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    return [
      for (final w in windows)
        '${formatMinute(w.startMinute)} – ${formatMinute(w.endMinute)}',
    ].join(', ');
  }

  final lines = <(String, String)>[];
  var day = DateTime.monday;
  while (day <= DateTime.sunday) {
    final these = hours(day);
    if (these.isEmpty) {
      day++;
      continue;
    }
    var last = day;
    while (last < DateTime.sunday && hours(last + 1) == these) {
      last++;
    }
    lines.add((_days(day, last, locale), these));
    day = last + 1;
  }
  return lines;
}

/// "7:00"; midnight at the end of a window is "24:00".
String formatMinute(int minute) =>
    '${minute ~/ 60}:${(minute % 60).toString().padLeft(2, '0')}';

String _days(int first, int last, String locale) {
  final from = _capitalized(_dayName(first, locale));
  if (first == last) return from;
  // As the language writes it mid-sentence: "viernes", "Friday".
  final to = _dayName(last, locale);
  final spanish = locale.startsWith('es');
  if (last == first + 1) return '$from ${spanish ? 'y' : 'and'} $to';
  return '$from ${spanish ? 'a' : 'to'} $to';
}

/// The weekday's name ("lunes", "Monday"): 2024-01-01 was a Monday.
String _dayName(int day, String locale) =>
    DateFormat.EEEE(locale).format(DateTime(2024, 1, day));

String _capitalized(String name) => name[0].toUpperCase() + name.substring(1);
