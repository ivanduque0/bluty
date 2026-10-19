import 'package:freezed_annotation/freezed_annotation.dart';

part 'weekly_schedule.freezed.dart';

/// The days a schedule is written in, in week order.
enum Weekday { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

/// When a member may open: a day and hours ("08:00"–"14:00"; "24:00" ends the
/// day), in the contract's time zone.
@freezed
abstract class WeeklyWindow with _$WeeklyWindow {
  const factory WeeklyWindow({
    required Weekday day,
    required String start,
    required String end,
  }) = _WeeklyWindow;
}

/// Consecutive days with the same hours ("Lun–Vie 8:00–14:00").
@freezed
abstract class ScheduleGroup with _$ScheduleGroup {
  const factory ScheduleGroup({
    required Weekday from,
    required Weekday to,
    required String start,
    required String end,
  }) = _ScheduleGroup;
}

/// [windows] as people read them: in week order, consecutive days with the
/// same hours together.
List<ScheduleGroup> groupSchedule(List<WeeklyWindow> windows) {
  final sorted = [...windows]
    ..sort(
      (a, b) => a.day.index != b.day.index
          ? a.day.index.compareTo(b.day.index)
          : a.start.compareTo(b.start),
    );
  final groups = <ScheduleGroup>[];
  for (final window in sorted) {
    final joined = groups.indexed.where(
      (entry) =>
          entry.$2.start == window.start &&
          entry.$2.end == window.end &&
          entry.$2.to.index == window.day.index - 1,
    );
    if (joined.firstOrNull case (final index, final group)?) {
      groups[index] = group.copyWith(to: window.day);
    } else {
      groups.add(
        ScheduleGroup(
          from: window.day,
          to: window.day,
          start: window.start,
          end: window.end,
        ),
      );
    }
  }
  return groups..sort(
    (a, b) => a.from.index != b.from.index
        ? a.from.index.compareTo(b.from.index)
        : a.start.compareTo(b.start),
  );
}
