import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/theme/bluty_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the light theme uses the Laguna palette and Plus Jakarta Sans', () {
    final theme = BlutyTheme.light();

    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, const Color(0xFF12A594));
    expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF4F7F6));
    expect(theme.textTheme.bodyMedium?.fontFamily, BlutyTheme.fontFamily);
    final button = theme.filledButtonTheme.style?.textStyle?.resolve({});
    expect(button?.fontFamily, BlutyTheme.fontFamily);
    expect(theme.extension<BlutyColors>(), BlutyColors.light);
  });

  test('the dark theme uses Laguna oscuro, with dark text on the green', () {
    final theme = BlutyTheme.dark();

    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, const Color(0xFF14B8A6));
    expect(theme.colorScheme.onPrimary, const Color(0xFF04201D));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF0B1416));
    expect(theme.extension<BlutyColors>(), BlutyColors.dark);
  });

  test('the type scale follows the style guide', () {
    final text = BlutyTheme.light().textTheme;

    expect(text.headlineSmall?.fontSize, 24);
    expect(text.headlineSmall?.fontWeight, FontWeight.w700);
    expect(text.titleLarge?.fontSize, 18);
    expect(text.bodyMedium?.fontSize, 15);
    expect(text.bodySmall?.fontSize, 13);
  });
}
