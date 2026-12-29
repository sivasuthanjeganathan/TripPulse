import 'package:material_ui/material_ui.dart';

abstract final class TripPulseTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final colors =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFF83ACFF) : const Color(0xFF2563EB),
          onPrimary: dark ? const Color(0xFF0D1525) : Colors.white,
          surface: dark ? const Color(0xFF152136) : Colors.white,
          onSurface: dark ? const Color(0xFFE3EBF9) : const Color(0xFF142440),
          outlineVariant: dark
              ? const Color(0xFF283953)
              : const Color(0xFFE3EAF4),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF0D1525)
          : const Color(0xFFF6F8FC),
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
