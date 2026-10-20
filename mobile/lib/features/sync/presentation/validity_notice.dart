import 'dart:async';

import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// How long the data lets the app open without internet, on Inicio and on
/// Abrir, in two parts placed apart: [ValidityNotice.warning] first of all on
/// the screen, [ValidityNotice.line] where it fits.
///
/// Kept current while shown: redrawn when the day count changes and when the
/// app comes back (timers may not run in the background), so each part
/// appears or goes as the days pass.
class ValidityNotice extends StatefulWidget {
  /// [warnDays] left or fewer: a warning to update; expired: that it can't
  /// open over Bluetooth until it does. Both with "Actualizar ahora". Nothing
  /// otherwise. Spaced from what follows when shown.
  const ValidityNotice.warning({
    required this.validity,
    required Future<bool> Function() this.onUpdate,
    super.key,
  }) : _warning = true;

  /// More than [warnDays] left: "Datos al día · válidos N días más sin
  /// internet". Nothing otherwise.
  const ValidityNotice.line({required this.validity, super.key})
    : onUpdate = null,
      _warning = false;

  final SyncValidity validity;

  /// A sync; true if the data was updated.
  final Future<bool> Function()? onUpdate;

  final bool _warning;

  /// From this many days left (or fewer), the warning shows.
  static const warnDays = 3;

  @override
  State<ValidityNotice> createState() => _ValidityNoticeState();
}

class _ValidityNoticeState extends State<ValidityNotice> {
  late final AppLifecycleListener _lifecycle;
  Timer? _nextChange;
  bool _updating = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _schedule();
  }

  @override
  void didUpdateWidget(ValidityNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.validity != widget.validity) {
      _failed = false;
      _schedule();
    }
  }

  @override
  void dispose() {
    _nextChange?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    _schedule();
  }

  /// The count drops when a whole day is used up, and the data expires at
  /// `validUntil`; a second later, to be past it.
  void _schedule() {
    _nextChange?.cancel();
    final now = DateTime.now();
    final validity = widget.validity;
    if (!validity.isValidAt(now)) return;
    final change = validity.validUntil.subtract(
      Duration(days: validity.daysLeftAt(now)),
    );
    _nextChange = Timer(
      change.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }

  Future<void> _update() async {
    if (_updating) return;
    setState(() {
      _updating = true;
      _failed = false;
    });
    final updated = await widget.onUpdate!();
    if (!mounted) return;
    setState(() {
      _updating = false;
      _failed = !updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final validity = widget.validity;
    final valid = validity.isValidAt(now);
    final daysLeft = validity.daysLeftAt(now);

    final quiet = valid && daysLeft > ValidityNotice.warnDays;
    if (!widget._warning) {
      return quiet
          ? _QuietLine(text: l10n.dataValid(daysLeft))
          : const SizedBox.shrink();
    }
    if (quiet) return const SizedBox.shrink();
    return _Warning(
      expired: !valid,
      title: valid ? l10n.dataExpiring(daysLeft) : l10n.dataExpiredTitle,
      body: valid
          ? l10n.dataExpiringBody
          : l10n.dataExpiredBody(now.difference(validity.syncedAt).inDays),
      updating: _updating,
      failed: _failed,
      onUpdate: () => unawaited(_update()),
    );
  }
}

/// "Datos al día · válidos 6 días más sin internet".
class _QuietLine extends StatelessWidget {
  const _QuietLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// Amber when about to expire, red once expired.
class _Warning extends StatelessWidget {
  const _Warning({
    required this.expired,
    required this.title,
    required this.body,
    required this.updating,
    required this.failed,
    required this.onUpdate,
  });

  final bool expired;
  final String title;
  final String body;
  final bool updating;
  final bool failed;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final (background, accent, ink) = expired
        ? (c.dangerSoft, c.danger, c.dangerText)
        : (c.warningSoft, c.warning, c.onWarningSoft);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            expired ? Icons.error_outline_rounded : Icons.schedule_rounded,
            color: accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(body, style: text.bodySmall?.copyWith(color: ink)),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: updating ? null : onUpdate,
                  child: updating
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.updateNow),
                ),
                if (failed) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.updateFailed,
                    style: text.bodySmall?.copyWith(color: ink),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
