import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:flutter/material.dart';

/// The home's tile: an icon in a soft box, a title, an optional subtitle and,
/// when it leads somewhere, a chevron.
class ActionTile extends StatelessWidget {
  const ActionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.accent = true,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Shown after the texts, before the chevron (e.g. a `StatusChip`).
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Teal icon box; false for a neutral one (e.g. "My profile").
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent ? c.primarySoft : c.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: accent ? c.primaryText : c.inkSoft,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: text.bodySmall),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: c.inkMuted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
