import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const family = 'Inter';
  // Prefer installed script fonts, then let the platform resolve missing glyphs.
  static const fallbacks = [
    'Noto Sans Sinhala',
    'Noto Sans Tamil',
    'sans-serif',
  ];

  static TextStyle _style(
    double size,
    double line,
    FontWeight weight, [
    double spacing = 0,
  ]) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallbacks,
    fontWeight: weight,
    fontSize: size,
    height: line / size,
    letterSpacing: spacing,
  );

  static final _display = _style(36, 42, FontWeight.w600, -1.25);
  static final _h1 = _style(30, 36, FontWeight.w600, -.9);
  static final _h2 = _style(24, 31, FontWeight.w600, -.65);
  static final _h3 = _style(20, 27, FontWeight.w600, -.45);
  static final _title = _style(16, 23, FontWeight.w500, -.15);
  static final _caption = _style(13, 18, FontWeight.w500);

  static final textTheme = TextTheme(
    displayLarge: _display,
    displayMedium: _display,
    displaySmall: _h1,
    headlineLarge: _h1,
    headlineMedium: _h2,
    headlineSmall: _h3,
    titleLarge: _h3,
    titleMedium: _title,
    titleSmall: _style(14, 20, FontWeight.w600),
    bodyLarge: _style(16, 25, FontWeight.w400, -.1),
    bodyMedium: _style(15, 22, FontWeight.w400, -.05),
    bodySmall: _style(13, 19, FontWeight.w400),
    labelLarge: _style(16, 22, FontWeight.w600, -.15),
    labelMedium: _style(14, 20, FontWeight.w500),
    labelSmall: _caption,
  );
}
