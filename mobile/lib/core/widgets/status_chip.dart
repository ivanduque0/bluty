import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:flutter/material.dart';

enum ChipTone { primary, neutral, warning, danger }

/// A small pill: a member's role, "Suspended", "Data expired".
class StatusChip extends StatelessWidget {
  const StatusChip({required this.label, required this.tone, super.key});

  final String label;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final (fill, color) = switch (tone) {
      ChipTone.primary => (c.primarySoft, c.onPrimarySoft),
      ChipTone.neutral => (c.surfaceAlt, c.inkSoft),
      ChipTone.warning => (c.warningSoft, c.warning),
      ChipTone.danger => (c.dangerSoft, c.dangerText),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, letterSpacing: 0),
      ),
    );
  }
}
