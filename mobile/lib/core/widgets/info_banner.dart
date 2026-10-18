import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:flutter/material.dart';

enum BannerTone { info, warning, danger }

/// A short notice on a soft fill: what the login binds to, why the session
/// ended, data about to expire.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    required this.tone,
    required this.message,
    this.title,
    super.key,
  });

  final BannerTone tone;
  final String message;

  /// Optional bold first line.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final (fill, iconColor, textColor, icon) = switch (tone) {
      BannerTone.info => (
        c.primarySoft,
        c.primaryText,
        c.onPrimarySoft,
        Icons.info_outline_rounded,
      ),
      BannerTone.warning => (
        c.warningSoft,
        c.warning,
        c.onWarningSoft,
        Icons.warning_amber_rounded,
      ),
      BannerTone.danger => (
        c.dangerSoft,
        c.dangerText,
        c.dangerText,
        Icons.error_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: title == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: text.bodyMedium?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(
                  message,
                  style: text.bodySmall?.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
