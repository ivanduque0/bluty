import 'package:flutter/material.dart';

/// The design's colour tokens (mobile/design/bluty-app.fig, "00 Style guide" and
/// "00b Dark palette"): "Laguna" in light mode, "Laguna oscuro" in dark mode.
///
/// Material's [ColorScheme] covers the common roles; these are the ones it has
/// no slot for (soft fills, the header gradient, warning). Read them with
/// `BlutyColors.of(context)`.
@immutable
class BlutyColors extends ThemeExtension<BlutyColors> {
  const BlutyColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.line,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.warning,
    required this.warningSoft,
    required this.onWarningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.dangerText,
    required this.internet,
    required this.internetSoft,
    required this.heroTop,
    required this.heroBottom,
    required this.headerBottom,
    required this.onHero,
    required this.onHeroSoft,
    required this.heroBadge,
    required this.onHeroBadge,
  });

  /// Action colour: buttons, focus, selected tab.
  final Color primary;
  final Color onPrimary;

  /// The primary colour for text and icons on plain backgrounds.
  final Color primaryText;

  /// Soft fills: icon boxes, info banners, the selected tab's pill.
  final Color primarySoft;
  final Color onPrimarySoft;

  /// Text: titles, body, and hints.
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;

  /// Borders and dividers.
  final Color line;

  final Color background;

  /// Cards and fields, and the quieter fill inside them.
  final Color surface;
  final Color surfaceAlt;

  final Color warning;
  final Color warningSoft;
  final Color onWarningSoft;

  final Color danger;
  final Color dangerSoft;
  final Color dangerText;

  /// Opening over the internet, apart from Bluetooth (the primary colour).
  final Color internet;
  final Color internetSoft;

  /// The login's hero gradient, top to bottom (a single colour in dark mode).
  final Color heroTop;
  final Color heroBottom;

  /// Where the home header's gradient ends (it starts at [heroTop]).
  final Color headerBottom;

  /// Text on the hero and the header.
  final Color onHero;
  final Color onHeroSoft;

  /// The logo tile and the avatar on the hero and the header.
  final Color heroBadge;
  final Color onHeroBadge;

  static const light = BlutyColors(
    primary: Color(0xFF12A594),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFF0D8A7C),
    primarySoft: Color(0xFFE8F7F4),
    onPrimarySoft: Color(0xFF0A6E63),
    ink: Color(0xFF0E1B2B),
    inkSoft: Color(0xFF4A5A6A),
    inkMuted: Color(0xFF8795A3),
    line: Color(0xFFE3EAE8),
    background: Color(0xFFF4F7F6),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF4F7F6),
    warning: Color(0xFFC27A12),
    warningSoft: Color(0xFFFFF4E0),
    onWarningSoft: Color(0xFF7A4B06),
    danger: Color(0xFFE5484D),
    dangerSoft: Color(0xFFFDECEC),
    dangerText: Color(0xFFC9353A),
    internet: Color(0xFF5160C9),
    internetSoft: Color(0xFFEEF0FF),
    heroTop: Color(0xFF14B8A6),
    heroBottom: Color(0xFF0A6E63),
    headerBottom: Color(0xFF0D8A7C),
    onHero: Color(0xFFFFFFFF),
    onHeroSoft: Color(0xFFCDEFE8),
    heroBadge: Color(0xFFFFFFFF),
    onHeroBadge: Color(0xFF0D8A7C),
  );

  static const dark = BlutyColors(
    primary: Color(0xFF14B8A6),
    onPrimary: Color(0xFF04201D),
    primaryText: Color(0xFF5EEAD4),
    primarySoft: Color(0xFF123A36),
    onPrimarySoft: Color(0xFF99F6E4),
    ink: Color(0xFFE8F1EF),
    inkSoft: Color(0xFFA5B6B3),
    inkMuted: Color(0xFF6F8380),
    line: Color(0xFF233336),
    background: Color(0xFF0B1416),
    surface: Color(0xFF142124),
    surfaceAlt: Color(0xFF1C2B2E),
    warning: Color(0xFFF2B94B),
    warningSoft: Color(0xFF3A2A10),
    onWarningSoft: Color(0xFFF2B94B),
    danger: Color(0xFFFF6B70),
    dangerSoft: Color(0xFF3A1618),
    dangerText: Color(0xFFFF6B70),
    internet: Color(0xFF8F9BFF),
    internetSoft: Color(0xFF1E2340),
    heroTop: Color(0xFF0F3B37),
    heroBottom: Color(0xFF0F3B37),
    headerBottom: Color(0xFF0F3B37),
    onHero: Color(0xFFF2FBF9),
    onHeroSoft: Color(0xFF8FD9CC),
    heroBadge: Color(0xFF1A4A45),
    onHeroBadge: Color(0xFF5EEAD4),
  );

  /// Falls back to the palette for the theme's brightness when the theme
  /// wasn't built by `BlutyTheme` (e.g. a bare `MaterialApp` in a test).
  static BlutyColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<BlutyColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  BlutyColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryText,
    Color? primarySoft,
    Color? onPrimarySoft,
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? line,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? warning,
    Color? warningSoft,
    Color? onWarningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? dangerText,
    Color? internet,
    Color? internetSoft,
    Color? heroTop,
    Color? heroBottom,
    Color? headerBottom,
    Color? onHero,
    Color? onHeroSoft,
    Color? heroBadge,
    Color? onHeroBadge,
  }) => BlutyColors(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryText: primaryText ?? this.primaryText,
    primarySoft: primarySoft ?? this.primarySoft,
    onPrimarySoft: onPrimarySoft ?? this.onPrimarySoft,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    inkMuted: inkMuted ?? this.inkMuted,
    line: line ?? this.line,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    onWarningSoft: onWarningSoft ?? this.onWarningSoft,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
    dangerText: dangerText ?? this.dangerText,
    internet: internet ?? this.internet,
    internetSoft: internetSoft ?? this.internetSoft,
    heroTop: heroTop ?? this.heroTop,
    heroBottom: heroBottom ?? this.heroBottom,
    headerBottom: headerBottom ?? this.headerBottom,
    onHero: onHero ?? this.onHero,
    onHeroSoft: onHeroSoft ?? this.onHeroSoft,
    heroBadge: heroBadge ?? this.heroBadge,
    onHeroBadge: onHeroBadge ?? this.onHeroBadge,
  );

  @override
  BlutyColors lerp(BlutyColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return BlutyColors(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryText: mix(primaryText, other.primaryText),
      primarySoft: mix(primarySoft, other.primarySoft),
      onPrimarySoft: mix(onPrimarySoft, other.onPrimarySoft),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      inkMuted: mix(inkMuted, other.inkMuted),
      line: mix(line, other.line),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      onWarningSoft: mix(onWarningSoft, other.onWarningSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      dangerText: mix(dangerText, other.dangerText),
      internet: mix(internet, other.internet),
      internetSoft: mix(internetSoft, other.internetSoft),
      heroTop: mix(heroTop, other.heroTop),
      heroBottom: mix(heroBottom, other.heroBottom),
      headerBottom: mix(headerBottom, other.headerBottom),
      onHero: mix(onHero, other.onHero),
      onHeroSoft: mix(onHeroSoft, other.onHeroSoft),
      heroBadge: mix(heroBadge, other.heroBadge),
      onHeroBadge: mix(onHeroBadge, other.onHeroBadge),
    );
  }
}
