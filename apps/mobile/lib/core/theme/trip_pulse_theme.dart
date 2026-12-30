import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_semantic_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';
import 'component_themes.dart';

export 'app_colors.dart';
export 'app_semantic_colors.dart';
export 'app_tokens.dart';
export 'app_typography.dart';

abstract final class TripPulseTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);
  static final reducedLight = _build(Brightness.light, reduced: true);
  static final reducedDark = _build(Brightness.dark, reduced: true);

  static ThemeData _build(Brightness brightness, {bool reduced = false}) {
    final night = brightness == Brightness.dark;
    final semantic = night ? AppSemanticColors.dark : AppSemanticColors.light;
    final palette = night ? AppPalette.graphite : AppPalette.porcelain;
    final colors =
        ColorScheme.fromSeed(
          seedColor: palette.action,
          brightness: brightness,
        ).copyWith(
          primary: palette.action,
          onPrimary: palette.onAction,
          primaryContainer: palette.softAccent,
          onPrimaryContainer: palette.action,
          secondary: palette.secondaryText,
          onSecondary: palette.onAction,
          secondaryContainer: palette.secondarySurface,
          onSecondaryContainer: palette.text,
          error: semantic.error.base,
          onError: palette.onAction,
          errorContainer: semantic.error.container,
          onErrorContainer: semantic.error.onContainer,
          surface: palette.surface,
          onSurface: palette.text,
          onSurfaceVariant: palette.secondaryText,
          surfaceContainerLowest: night ? palette.canvas : palette.surface,
          surfaceContainerLow: palette.secondarySurface,
          surfaceContainer: palette.surface,
          surfaceContainerHigh: palette.elevated,
          surfaceContainerHighest: palette.border,
          surfaceBright: palette.elevated,
          surfaceDim: night ? palette.canvas : palette.secondarySurface,
          surfaceTint: Colors.transparent,
          outline: palette.outline,
          outlineVariant: palette.border,
          inverseSurface: palette.text,
          onInverseSurface: palette.surface,
          inversePrimary: night
              ? AppPalette.porcelain.action
              : AppPalette.graphite.action,
          scrim: palette.barrier,
          shadow: night ? Colors.transparent : AppElevation.shadow,
        );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: colors.surface,
      cardColor: colors.surface,
      shadowColor: colors.shadow,
      dividerColor: colors.outlineVariant,
      disabledColor: colors.onSurfaceVariant,
      hintColor: colors.onSurfaceVariant,
      focusColor: colors.primary.withValues(alpha: .12),
      hoverColor: colors.onSurface.withValues(alpha: .04),
      splashFactory: reduced ? NoSplash.splashFactory : InkRipple.splashFactory,
      pageTransitionsTheme: reduced
          ? AppMotion.reducedTransitions
          : AppMotion.transitions,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(color: colors.onSurface, size: AppSize.icon),
      fontFamily: AppTypography.family,
      fontFamilyFallback: AppTypography.fallbacks,
      textTheme: AppTypography.textTheme.apply(
        bodyColor: colors.onSurface,
        displayColor: colors.onSurface,
      ),
      primaryTextTheme: AppTypography.textTheme.apply(
        bodyColor: colors.onPrimary,
        displayColor: colors.onPrimary,
      ),
      extensions: [semantic],
    );
    return AppComponents.apply(theme, reduced: reduced);
  }
}
