import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:bluty/features/unit/presentation/schedule_summary.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// A member's weekly hours, as in the design's "Horario": one row per group of
/// days ("Lun – Vie" / "8:00 – 14:00") with a button to remove it, and
/// "Agregar horario". Used when adding a member and when editing one.
class WeeklyScheduleEditor extends StatelessWidget {
  const WeeklyScheduleEditor({
    required this.windows,
    required this.onChanged,
    super.key,
  });

  final List<WeeklyWindow> windows;
  final ValueChanged<List<WeeklyWindow>> onChanged;

  void _remove(ScheduleGroup group) => onChanged([
    for (final window in windows)
      if (!_belongsTo(window, group)) window,
  ]);

  static bool _belongsTo(WeeklyWindow window, ScheduleGroup group) =>
      window.start == group.start &&
      window.end == group.end &&
      window.day.index >= group.from.index &&
      window.day.index <= group.to.index;

  Future<void> _add(BuildContext context) async {
    final added = await showModalBottomSheet<List<WeeklyWindow>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddWindowSheet(),
    );
    if (added == null || added.isEmpty) return;
    onChanged([
      ...windows,
      for (final window in added)
        if (!windows.contains(window)) window,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final group in groupSchedule(windows)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      groupDays(l10n, group),
                      style: text.labelMedium?.copyWith(color: c.primaryText),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(groupHours(group), style: text.bodyLarge),
                  ),
                  IconButton(
                    tooltip: l10n.removeWindow,
                    icon: Icon(Icons.close_rounded, color: c.inkMuted),
                    onPressed: () => _remove(group),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
          ],
          TextButton.icon(
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addScheduleWindow),
            onPressed: () => _add(context),
          ),
        ],
      ),
    );
  }
}

/// Which days, from when, until when. A "Hasta" of 00:00 means the end of the
/// day (24:00).
class _AddWindowSheet extends StatefulWidget {
  const _AddWindowSheet();

  @override
  State<_AddWindowSheet> createState() => _AddWindowSheetState();
}

class _AddWindowSheetState extends State<_AddWindowSheet> {
  final _days = <Weekday>{};
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 17, minute: 0);
  String? _error;

  static String _format(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  String get _startText => _format(_start);

  /// Midnight as an end is the end of the day.
  String get _endText =>
      _end.hour == 0 && _end.minute == 0 ? '24:00' : _format(_end);

  Future<void> _pick({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked == null) return;
    setState(() => start ? _start = picked : _end = picked);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (_days.isEmpty) {
      setState(() => _error = l10n.scheduleNoDays);
      return;
    }
    // "HH:mm" compares as text; overnight windows aren't offered here.
    if (_endText.compareTo(_startText) <= 0) {
      setState(() => _error = l10n.scheduleEndBeforeStart);
      return;
    }
    Navigator.of(context).pop([
      for (final day in Weekday.values)
        if (_days.contains(day))
          WeeklyWindow(day: day, start: _startText, end: _endText),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.addScheduleWindow, style: text.titleMedium),
            const SizedBox(height: 16),
            Text(l10n.scheduleDays, style: text.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final day in Weekday.values)
                  FilterChip(
                    label: Text(weekdayShort(l10n, day)),
                    selected: _days.contains(day),
                    onSelected: (selected) => setState(() {
                      selected ? _days.add(day) : _days.remove(day);
                      _error = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _TimeButton(
                    label: l10n.scheduleFrom,
                    value: _startText,
                    onPressed: () => _pick(start: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeButton(
                    label: l10n.scheduleTo,
                    value: _endText,
                    onPressed: () => _pick(start: false),
                  ),
                ),
              ],
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: text.bodySmall?.copyWith(color: c.dangerText)),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.labelMedium),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          icon: const Icon(Icons.schedule_rounded),
          label: Text(value),
          onPressed: onPressed,
        ),
      ],
    );
  }
}
