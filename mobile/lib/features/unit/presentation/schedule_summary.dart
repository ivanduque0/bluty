import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/l10n/app_localizations.dart';

/// "Lun–Vie 8:00–14:00 · Sáb 9:00–12:00": a member's schedule in one line.
String scheduleSummary(AppLocalizations l10n, List<WeeklyWindow> windows) => [
  for (final group in groupSchedule(windows))
    [
      _days(l10n, group, separator: '–'),
      '${_hour(group.start)}–${_hour(group.end)}',
    ].join(' '),
].join(' · ');

/// "Lun – Vie": a group's days, as the edit screen shows them.
String groupDays(AppLocalizations l10n, ScheduleGroup group) =>
    _days(l10n, group, separator: ' – ');

/// "8:00 – 14:00": a group's hours, as the edit screen shows them.
String groupHours(ScheduleGroup group) =>
    '${_hour(group.start)} – ${_hour(group.end)}';

String _days(
  AppLocalizations l10n,
  ScheduleGroup group, {
  required String separator,
}) => group.from == group.to
    ? weekdayShort(l10n, group.from)
    : '${weekdayShort(l10n, group.from)}$separator'
          '${weekdayShort(l10n, group.to)}';

/// "08:00" → "8:00"; "24:00" stays.
String _hour(String time) => time.startsWith('0') ? time.substring(1) : time;

String weekdayShort(AppLocalizations l10n, Weekday day) => switch (day) {
  Weekday.monday => l10n.weekdayMon,
  Weekday.tuesday => l10n.weekdayTue,
  Weekday.wednesday => l10n.weekdayWed,
  Weekday.thursday => l10n.weekdayThu,
  Weekday.friday => l10n.weekdayFri,
  Weekday.saturday => l10n.weekdaySat,
  Weekday.sunday => l10n.weekdaySun,
};
