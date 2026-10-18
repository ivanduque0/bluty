import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:flutter/material.dart';

/// The app's Material theme, built from the design's tokens ([BlutyColors]),
/// type scale and radii (14 · 18 · 24 · pill).
abstract final class BlutyTheme {
  /// Bundled in assets/fonts (not downloaded): the app must look right offline.
  static const fontFamily = 'PlusJakartaSans';

  static ThemeData light() => _build(Brightness.light, BlutyColors.light);

  static ThemeData dark() => _build(Brightness.dark, BlutyColors.dark);

  static ThemeData _build(Brightness brightness, BlutyColors c) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.primary,
          brightness: brightness,
        ).copyWith(
          primary: c.primary,
          onPrimary: c.onPrimary,
          primaryContainer: c.primarySoft,
          onPrimaryContainer: c.onPrimarySoft,
          secondary: c.primaryText,
          error: c.danger,
          errorContainer: c.dangerSoft,
          onErrorContainer: c.dangerText,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.inkSoft,
          surfaceContainerHighest: c.surfaceAlt,
          outline: c.line,
          outlineVariant: c.line,
        );
    // The family goes on every style here, not only through ThemeData's
    // fontFamily: the button styles below take these styles as they are.
    final text = _textTheme(c).apply(fontFamily: fontFamily);

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      dividerColor: c.line,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: c.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.primary.withValues(alpha: 0.5),
          disabledForegroundColor: c.onPrimary,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: _rounded18,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primaryText,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          side: BorderSide(color: c.line),
          shape: _rounded18,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primaryText,
          shape: _rounded18,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: c.inkMuted),
        enabledBorder: _field(c.line, 1),
        disabledBorder: _field(c.line, 1),
        focusedBorder: _field(c.primary, 2),
        errorBorder: _field(c.danger, 2),
        focusedErrorBorder: _field(c.danger, 2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      textSelectionTheme: TextSelectionThemeData(cursorColor: c.primary),
    );
  }

  /// "00 Style guide" › Tipografía.
  static TextTheme _textTheme(BlutyColors c) => TextTheme(
    // Display 34 / ExtraBold.
    displaySmall: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      color: c.ink,
    ),
    // Name in the home header (26 / ExtraBold).
    headlineMedium: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      color: c.ink,
    ),
    // Title 24 / Bold.
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: c.ink,
    ),
    // Headline 18 / Bold.
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: c.ink,
    ),
    // Tile titles (16 / Bold).
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: c.ink,
    ),
    // Body strong 16 / SemiBold.
    titleSmall: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: c.ink,
    ),
    // Field text (16 / Regular).
    bodyLarge: TextStyle(fontSize: 16, color: c.ink),
    // Body 15 / Regular.
    bodyMedium: TextStyle(fontSize: 15, height: 1.4, color: c.ink),
    // Caption 13 / Regular.
    bodySmall: TextStyle(fontSize: 13, height: 1.45, color: c.inkSoft),
    // Buttons (16 / Bold).
    labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    // Field labels (13 / SemiBold).
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: c.inkSoft,
    ),
    // Overline and chips (12 / Bold).
    labelSmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: c.inkMuted,
    ),
  );

  static final _rounded18 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  );

  static OutlineInputBorder _field(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}
