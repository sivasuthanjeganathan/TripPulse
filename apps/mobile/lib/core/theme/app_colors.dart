import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const blue = Color(0xFF2563EB);
  static const deepBlue = Color(0xFF1E3A8A);
  static const sky = Color(0xFF38BDF8);
  static const cyan = Color(0xFF06B6D4);
  static const navy = Color(0xFF0F172A);
  static const softBlue = Color(0xFFEFF6FF);

  static const accent = LinearGradient(colors: [blue, sky, cyan]);
  static const heroLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepBlue, blue],
  );
  static const heroDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, Color(0xFF1C448F)],
  );
}

/// Functional colors are independent of the official brand artwork.
/// Widgets consume these through ThemeData and ColorScheme.
abstract final class AppPalette {
  static const porcelain = (
    canvas: Color(0xFFFAFAF9),
    surface: Colors.white,
    secondarySurface: Color(0xFFF2F3F5),
    elevated: Colors.white,
    text: Color(0xFF171A20),
    secondaryText: Color(0xFF5F6673),
    action: Color(0xFF2454D6),
    onAction: Colors.white,
    softAccent: Color(0xFFEDF2FF),
    border: Color(0xFFE5E7EB),
    outline: Color(0xFF797F8A),
    barrier: Color(0x52111214),
  );

  static const graphite = (
    canvas: Color(0xFF111214),
    surface: Color(0xFF191B20),
    secondarySurface: Color(0xFF22252B),
    elevated: Color(0xFF292D35),
    text: Color(0xFFF4F5F7),
    secondaryText: Color(0xFFA5ACB8),
    action: Color(0xFFA3BCFF),
    onAction: Color(0xFF111214),
    softAccent: Color(0xFF202B45),
    border: Color(0xFF30343B),
    outline: Color(0xFF868F9F),
    barrier: Color(0x80000000),
  );
}
