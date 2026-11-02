import 'package:bluty/app/router.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The pieces of an opening's full screens, over Bluetooth or the internet:
/// the header, "¡Puerta abierta!" and the other results.

void _home(BuildContext context) => const HomeRoute().go(context);

/// Back, the gate and how it's being opened.
class OpeningHeader extends StatelessWidget {
  const OpeningHeader({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        IconButton.outlined(
          tooltip: l10n.back,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => context.pop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleLarge),
              Text(subtitle, style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// Frame 12: the gate opened, [subtitle] (where and when) and the way it was
/// opened ([channelIcon], [channelLabel]).
class OpenedView extends StatelessWidget {
  const OpenedView({
    required this.subtitle,
    required this.channelIcon,
    required this.channelLabel,
    super.key,
  });

  final String subtitle;
  final IconData channelIcon;
  final String channelLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.heroTop, c.heroBottom],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Center(
                  child: Container(
                    width: 260,
                    height: 260,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.onHero.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: c.onHero,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 84,
                        color: c.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.openedTitle,
                  style: text.headlineMedium?.copyWith(
                    color: c.onHero,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: text.bodyLarge?.copyWith(color: c.onHeroSoft),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.heroBottom,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(channelIcon, size: 16, color: c.onHeroSoft),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            channelLabel,
                            style: text.labelLarge?.copyWith(
                              color: c.onHeroSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: c.onHero,
                    foregroundColor: c.primaryText,
                  ),
                  onPressed: () => _home(context),
                  child: Text(l10n.openedDone),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The colours of a result's rings and icon.
typedef OpeningTone = ({Color soft, Color strong});

/// Frames 13, 21, 22, 24: rings with an icon, a title, why, maybe more, and
/// the way out. [onRetry] adds a main button ("Reintentar" unless
/// [retryLabel] says otherwise).
class OpeningResultView extends StatelessWidget {
  const OpeningResultView({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.icon,
    required this.heading,
    required this.body,
    this.extra,
    this.onRetry,
    this.retryLabel,
    super.key,
  });

  final String title;
  final String subtitle;
  final OpeningTone tone;
  final IconData icon;
  final String heading;
  final String body;
  final Widget? extra;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OpeningHeader(title: title, subtitle: subtitle),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: 220,
                          height: 220,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tone.soft,
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Color.alphaBlend(
                                tone.strong.withValues(alpha: 0.12),
                                tone.soft,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 64, color: tone.strong),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          heading,
                          style: text.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          body,
                          style: text.bodyLarge?.copyWith(color: c.inkSoft),
                          textAlign: TextAlign.center,
                        ),
                        if (extra case final extra?) ...[
                          const SizedBox(height: 24),
                          extra,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (onRetry case final retry?) ...[
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: retry,
                  child: Text(retryLabel ?? l10n.retry),
                ),
                const SizedBox(height: 8),
              ],
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _home(context),
                child: Text(l10n.backHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Frame 22's "Quién puede cambiarlo…".
class OpeningNote extends StatelessWidget {
  const OpeningNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: c.inkSoft),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: c.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}
