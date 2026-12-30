import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Base is the signal color. Use foreground on plain surfaces and
/// onContainer for labels and icons within a semantic surface.
@immutable
class SemanticTone {
  const SemanticTone({
    required this.base,
    required this.foreground,
    required this.container,
    required this.border,
    required this.onContainer,
  });

  final Color base, foreground, container, border, onContainer;

  SemanticTone lerp(SemanticTone other, double t) => SemanticTone(
    base: Color.lerp(base, other.base, t)!,
    foreground: Color.lerp(foreground, other.foreground, t)!,
    container: Color.lerp(container, other.container, t)!,
    border: Color.lerp(border, other.border, t)!,
    onContainer: Color.lerp(onContainer, other.onContainer, t)!,
  );
}

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.error,
    required this.warning,
    required this.info,
    required this.neutral,
  });

  final SemanticTone success, error, warning, info, neutral;

  static const light = AppSemanticColors(
    success: SemanticTone(
      base: Color(0xFF16A34A),
      foreground: Color(0xFF15713B),
      container: Color(0xFFEAF9EF),
      border: Color(0xFF31905C),
      onContainer: Color(0xFF115A32),
    ),
    error: SemanticTone(
      base: Color(0xFFDC2626),
      foreground: Color(0xFFB91C1C),
      container: Color(0xFFFFEEEE),
      border: Color(0xFFD04B4B),
      onContainer: Color(0xFF991B1B),
    ),
    warning: SemanticTone(
      base: Color(0xFFD97706),
      foreground: Color(0xFF924508),
      container: Color(0xFFFFF5DB),
      border: Color(0xFFB56910),
      onContainer: Color(0xFF783D09),
    ),
    info: SemanticTone(
      base: AppColors.blue,
      foreground: Color(0xFF1D4ED8),
      container: AppColors.softBlue,
      border: Color(0xFF4D79D8),
      onContainer: AppColors.deepBlue,
    ),
    neutral: SemanticTone(
      base: Color(0xFF64748B),
      foreground: Color(0xFF475569),
      container: Color(0xFFF1F5F9),
      border: Color(0xFF748398),
      onContainer: Color(0xFF334155),
    ),
  );

  static const dark = AppSemanticColors(
    success: SemanticTone(
      base: Color(0xFF4ADE80),
      foreground: Color(0xFF4ADE80),
      container: Color(0xFF10372D),
      border: Color(0xFF37AC71),
      onContainer: Color(0xFF96F1BE),
    ),
    error: SemanticTone(
      base: Color(0xFFF87171),
      foreground: Color(0xFFFF9090),
      container: Color(0xFF48232E),
      border: Color(0xFFE46471),
      onContainer: Color(0xFFFFB5B5),
    ),
    warning: SemanticTone(
      base: Color(0xFFFBBF24),
      foreground: Color(0xFFFBBF24),
      container: Color(0xFF402F18),
      border: Color(0xFFD99621),
      onContainer: Color(0xFFFFDB88),
    ),
    info: SemanticTone(
      base: Color(0xFF60A5FA),
      foreground: Color(0xFF86BAFF),
      container: Color(0xFF173356),
      border: Color(0xFF5E94DE),
      onContainer: Color(0xFFBBD9FF),
    ),
    neutral: SemanticTone(
      base: Color(0xFF94A3B8),
      foreground: Color(0xFFB0BED3),
      container: Color(0xFF24334A),
      border: Color(0xFF8095B3),
      onContainer: Color(0xFFD3DFEF),
    ),
  );

  @override
  AppSemanticColors copyWith({
    SemanticTone? success,
    SemanticTone? error,
    SemanticTone? warning,
    SemanticTone? info,
    SemanticTone? neutral,
  }) => AppSemanticColors(
    success: success ?? this.success,
    error: error ?? this.error,
    warning: warning ?? this.warning,
    info: info ?? this.info,
    neutral: neutral ?? this.neutral,
  );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) => other == null
      ? this
      : AppSemanticColors(
          success: success.lerp(other.success, t),
          error: error.lerp(other.error, t),
          warning: warning.lerp(other.warning, t),
          info: info.lerp(other.info, t),
          neutral: neutral.lerp(other.neutral, t),
        );
}

extension TripPulseSemantics on ThemeData {
  AppSemanticColors get semantic => extension<AppSemanticColors>()!;
}
