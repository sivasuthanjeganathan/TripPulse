import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/core/theme/trip_pulse_theme.dart';

void _contrast(Color ink, Color background, {double minimum = 4.5}) {
  final fg = Color.alphaBlend(ink, background).computeLuminance();
  final bg = background.computeLuminance();
  final ratio = (math.max(fg, bg) + .05) / (math.min(fg, bg) + .05);
  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason: '$ink on $background gives ${ratio.toStringAsFixed(2)} to 1',
  );
}

void main() {
  for (final brightness in Brightness.values) {
    final dark = brightness == Brightness.dark;
    final theme = dark ? TripPulseTheme.dark : TripPulseTheme.light;
    final c = theme.colorScheme;
    final semantic = theme.semantic;
    final tones = [
      semantic.success,
      semantic.error,
      semantic.warning,
      semantic.info,
      semantic.neutral,
    ];

    test(
      '${brightness.name} Material 3 maps the TripPulse palette and semantic extension',
      () {
        expect(theme.useMaterial3, isTrue);
        expect(theme.brightness, brightness);
        expect(
          semantic,
          same(dark ? AppSemanticColors.dark : AppSemanticColors.light),
        );
        expect(
          [
            theme.scaffoldBackgroundColor,
            c.surface,
            c.surfaceContainerLow,
            c.onSurface,
            c.onSurfaceVariant,
            c.outlineVariant,
            c.primary,
            c.primaryContainer,
            c.secondaryContainer,
            c.surfaceContainerHigh,
            c.onPrimary,
          ].map((color) => color.toARGB32()),
          dark
              ? [
                  0xFF111214,
                  0xFF191B20,
                  0xFF22252B,
                  0xFFF4F5F7,
                  0xFFA5ACB8,
                  0xFF30343B,
                  0xFFA3BCFF,
                  0xFF202B45,
                  0xFF22252B,
                  0xFF292D35,
                  0xFF111214,
                ]
              : [
                  0xFFFAFAF9,
                  0xFFFFFFFF,
                  0xFFF2F3F5,
                  0xFF171A20,
                  0xFF5F6673,
                  0xFFE5E7EB,
                  0xFF2454D6,
                  0xFFEDF2FF,
                  0xFFF2F3F5,
                  0xFFFFFFFF,
                  0xFFFFFFFF,
                ],
        );
        expect(
          tones.map((tone) => tone.base.toARGB32()),
          dark
              ? [0xFF4ADE80, 0xFFF87171, 0xFFFBBF24, 0xFF60A5FA, 0xFF94A3B8]
              : [0xFF16A34A, 0xFFDC2626, 0xFFD97706, 0xFF2563EB, 0xFF64748B],
        );
        expect(c.error, semantic.error.base);
        expect(c.onErrorContainer, semantic.error.onContainer);
        expect(theme.cardTheme.elevation, dark ? 0 : 1);
      },
    );

    test(
      '${brightness.name} typography uses variable Inter, line heights and script fallback',
      () {
        final t = theme.textTheme;
        for (final (style, size, weight) in [
          (t.displayLarge!, 36, 600),
          (t.headlineLarge!, 30, 600),
          (t.headlineMedium!, 24, 600),
          (t.headlineSmall!, 20, 600),
          (t.titleMedium!, 16, 500),
          (t.bodyLarge!, 16, 400),
          (t.bodyMedium!, 15, 400),
          (t.bodySmall!, 13, 400),
          (t.labelLarge!, 16, 600),
          (t.labelSmall!, 13, 500),
        ]) {
          expect(style.fontFamily, 'Inter');
          expect(style.fontSize, size);
          expect(style.fontWeight!.value, weight);
          expect(style.height, greaterThan(1.1));
          expect(
            style.fontFamilyFallback,
            containsAll(['Noto Sans Sinhala', 'Noto Sans Tamil']),
          );
        }
      },
    );

    test('${brightness.name} text, selection, status and control contrast', () {
      for (final surface in [
        theme.scaffoldBackgroundColor,
        c.surface,
        c.surfaceContainerLow,
        c.surfaceContainerHigh,
      ]) {
        for (final color in [
          c.onSurface,
          c.onSurfaceVariant,
          c.primary,
          for (final tone in tones) tone.foreground,
        ]) {
          _contrast(color, surface);
        }
        _contrast(c.outline, surface, minimum: 3);
        // The signal red is used for boundaries. Text uses the error foreground.
        _contrast(c.error, surface, minimum: 3);
      }
      for (final tone in tones) {
        _contrast(tone.onContainer, tone.container);
        _contrast(tone.border, tone.container, minimum: 3);
      }
      for (final (fg, bg) in [
        (c.onPrimary, c.primary),
        (c.onPrimaryContainer, c.primaryContainer),
        (c.onSecondary, c.secondary),
        (c.onSecondaryContainer, c.secondaryContainer),
        (c.onTertiary, c.tertiary),
        (c.onTertiaryContainer, c.tertiaryContainer),
        (c.onError, c.error),
        (c.onErrorContainer, c.errorContainer),
        (theme.snackBarTheme.actionTextColor!, c.inverseSurface),
        (theme.snackBarTheme.contentTextStyle!.color!, c.inverseSurface),
        (
          theme.listTileTheme.selectedColor!,
          theme.listTileTheme.selectedTileColor!,
        ),
        (theme.inputDecorationTheme.hintStyle!.color!, c.surfaceContainerLow),
        (theme.inputDecorationTheme.errorStyle!.color!, c.surfaceContainerLow),
        (
          theme.dialogTheme.contentTextStyle!.color!,
          theme.dialogTheme.backgroundColor!,
        ),
        (
          theme.dialogTheme.titleTextStyle!.color!,
          theme.dialogTheme.backgroundColor!,
        ),
      ]) {
        _contrast(fg, bg);
      }
      for (final stop
          in (dark ? AppColors.heroDark : AppColors.heroLight).colors) {
        _contrast(Colors.white, stop);
      }
      _contrast(
        theme.progressIndicatorTheme.color!,
        theme.progressIndicatorTheme.linearTrackColor!,
        minimum: 3,
      );
      final states = <WidgetState>{WidgetState.selected};
      _contrast(
        theme.switchTheme.thumbColor!.resolve(states)!,
        theme.switchTheme.trackColor!.resolve(states)!,
        minimum: 3,
      );
      _contrast(
        theme.checkboxTheme.checkColor!.resolve(states)!,
        theme.checkboxTheme.fillColor!.resolve(states)!,
        minimum: 3,
      );
      _contrast(
        theme.radioTheme.fillColor!.resolve(states)!,
        c.surface,
        minimum: 3,
      );
      expect(
        theme.checkboxTheme.fillColor!.resolve({...states, WidgetState.error}),
        c.error,
      );
    });

    test(
      '${brightness.name} interactive boundaries and labels use accessible state colors',
      () {
        final input = theme.inputDecorationTheme;
        const focused = {WidgetState.focused};
        const selected = {WidgetState.selected};
        const disabled = {WidgetState.disabled};
        for (final (states, border) in [
          (<WidgetState>{}, input.enabledBorder!),
          (focused, input.focusedBorder!),
          ({WidgetState.error}, input.errorBorder!),
          ({WidgetState.error, WidgetState.focused}, input.focusedErrorBorder!),
          (disabled, input.disabledBorder!),
        ]) {
          final fill = WidgetStateProperty.resolveAs(input.fillColor!, states);
          final label = WidgetStateProperty.resolveAs(
            input.labelStyle!,
            states,
          );
          _contrast(label.color!, fill);
          if (!states.contains(WidgetState.disabled)) {
            _contrast(border.borderSide.color, fill, minimum: 3);
          }
        }
        final iconRing = theme.iconButtonTheme.style!.side!.resolve(focused)!;
        _contrast(iconRing.color, theme.scaffoldBackgroundColor, minimum: 3);
        final chip = theme.chipTheme;
        final bar = theme.navigationBarTheme;
        for (final states in [<WidgetState>{}, selected, focused]) {
          final chipColor = chip.color!.resolve(states)!;
          _contrast(
            WidgetStateProperty.resolveAs(chip.labelStyle!.color!, states),
            chipColor,
          );
          final side = WidgetStateProperty.resolveAs<BorderSide?>(
            chip.side,
            states,
          )!;
          _contrast(side.color, chipColor, minimum: 3);
          _contrast(
            bar.labelTextStyle!.resolve(states)!.color!,
            bar.backgroundColor!,
          );
          _contrast(
            bar.iconTheme!.resolve(states)!.color!,
            bar.backgroundColor!,
            minimum: 3,
          );
        }
        expect(bar.iconTheme!.resolve(selected)!.color, c.primary);
        expect(bar.indicatorColor, Colors.transparent);
        expect(c.outline, isNot(c.outlineVariant));
        expect(
          (theme.cardTheme.shape! as RoundedRectangleBorder).side,
          BorderSide.none,
        );
        expect(
          theme.elevatedButtonTheme.style!.backgroundColor!.resolve({}),
          c.surfaceContainerLow,
        );
        expect(
          theme.bottomSheetTheme.modalBackgroundColor,
          c.surfaceContainerHigh,
        );
        expect(
          theme.dialogTheme.barrierColor,
          theme.bottomSheetTheme.modalBarrierColor,
        );
      },
    );

    test(
      '${brightness.name} buttons preserve label contrast in each interaction state',
      () {
        for (final style in [
          theme.filledButtonTheme.style!,
          theme.elevatedButtonTheme.style!,
          theme.outlinedButtonTheme.style!,
          theme.textButtonTheme.style!,
        ]) {
          expect(
            style.minimumSize!.resolve({})!.height,
            greaterThanOrEqualTo(52),
          );
          for (final states in <Set<WidgetState>>[
            {},
            {WidgetState.pressed},
            {WidgetState.focused},
            {WidgetState.hovered},
            {WidgetState.disabled},
          ]) {
            final background = Color.alphaBlend(
              style.backgroundColor!.resolve(states)!,
              theme.scaffoldBackgroundColor,
            );
            final overlay =
                style.overlayColor!.resolve(states) ?? Colors.transparent;
            final actual = Color.alphaBlend(overlay, background);
            _contrast(style.foregroundColor!.resolve(states)!, actual);
            if (states.contains(WidgetState.focused)) {
              final ring = style.side!.resolve(states)!;
              expect(ring.width, 2);
              _contrast(ring.color, actual, minimum: 3);
            }
          }
        }
        expect(theme.inputDecorationTheme.focusedBorder!.borderSide.width, 2);
        expect(
          theme.inputDecorationTheme.focusedErrorBorder!.borderSide.color,
          c.error,
        );
        expect(
          theme.iconButtonTheme.style!.minimumSize!.resolve({}),
          const Size.square(48),
        );
      },
    );
  }

  test('official brand colors stay independent of the action palette', () {
    expect(
      [
        AppColors.blue,
        AppColors.deepBlue,
        AppColors.sky,
        AppColors.cyan,
        AppColors.navy,
        AppColors.softBlue,
      ].map((color) => color.toARGB32()),
      [0xFF2563EB, 0xFF1E3A8A, 0xFF38BDF8, 0xFF06B6D4, 0xFF0F172A, 0xFFEFF6FF],
    );
    for (final theme in [TripPulseTheme.dark, TripPulseTheme.light]) {
      expect(theme.colorScheme.primary, isNot(AppColors.blue));
    }
  });

  test('semantic roles interpolate with the theme and can be overridden independently', () {
    final a = TripPulseTheme.light;
    final b = TripPulseTheme.dark;
    final mid = ThemeData.lerp(a, b, .5).semantic;
    expect(
      mid.info.onContainer,
      Color.lerp(a.semantic.info.onContainer, b.semantic.info.onContainer, .5),
    );
    final custom = a.semantic.copyWith(success: b.semantic.success);
    expect(custom.success, b.semantic.success);
    expect(custom.error, a.semantic.error);
  });
}
