import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_semantic_colors.dart';
import 'app_tokens.dart';

/// Component defaults share the same state colors, including keyboard focus.
abstract final class AppComponents {
  static ThemeData apply(ThemeData theme, {required bool reduced}) {
    final c = theme.colorScheme;
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    final muted = c.onSurfaceVariant;
    final active = c.primary;
    final elevation = dark ? AppElevation.flat : AppElevation.low;
    final modal = dark ? AppElevation.flat : AppElevation.modal;

    WidgetStateProperty<Color?> overlay(Color ink) =>
        WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          if (states.contains(WidgetState.focused)) {
            return ink.withValues(alpha: .08);
          }
          if (states.contains(WidgetState.pressed)) {
            return ink.withValues(alpha: .09);
          }
          if (states.contains(WidgetState.hovered)) {
            return ink.withValues(alpha: .04);
          }
          return null;
        });

    WidgetStateProperty<Color> enabled(Color color, Color disabled) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? disabled : color,
        );

    final controlColor = WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) return c.outline;
      if (states.contains(WidgetState.error)) return c.error;
      if (states.contains(WidgetState.selected) ||
          states.contains(WidgetState.focused)) {
        return c.primary;
      }
      return c.onSurfaceVariant;
    });
    final controlSide = WidgetStateBorderSide.resolveWith((states) {
      final focused = states.contains(WidgetState.focused);
      return BorderSide(
        color: focused || states.contains(WidgetState.selected)
            ? controlColor.resolve(states)
            : c.outline,
        width: focused ? 2 : 1,
      );
    });

    ButtonStyle button({
      required Color foreground,
      Color background = Colors.transparent,
      bool outlined = false,
    }) {
      final solid = background == c.primary;
      return ButtonStyle(
        textStyle: WidgetStatePropertyAll(text.labelLarge),
        shape: const WidgetStatePropertyAll(AppRadius.controlShape),
        minimumSize: const WidgetStatePropertyAll(
          Size(AppSize.touch, AppSize.button),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
        foregroundColor: enabled(foreground, muted),
        backgroundColor: enabled(
          background,
          background == Colors.transparent
              ? Colors.transparent
              : c.surfaceContainerHighest,
        ),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused) &&
              !states.contains(WidgetState.disabled)) {
            return BorderSide(color: solid ? c.onPrimary : c.primary, width: 2);
          }
          return outlined
              ? BorderSide(
                  color: states.contains(WidgetState.disabled)
                      ? c.outlineVariant
                      : c.outline,
                )
              : BorderSide.none;
        }),
        overlayColor: overlay(solid ? Colors.black : c.onSurface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(AppElevation.flat),
        animationDuration: reduced ? Duration.zero : AppMotion.micro,
      );
    }

    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: color, width: width),
        );
    final fieldColor = WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return muted;
      if (states.contains(WidgetState.error)) {
        return theme.semantic.error.foreground;
      }
      if (states.contains(WidgetState.focused)) return active;
      return c.onSurfaceVariant;
    });

    return theme.copyWith(
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: c.onSurface,
        titleTextStyle: text.titleMedium,
        toolbarHeight: AppSize.touch + AppSpacing.md,
        titleSpacing: AppSpacing.screen,
        actionsPadding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.flat,
        scrolledUnderElevation: AppElevation.flat,
        shadowColor: c.shadow,
        systemOverlayStyle:
            (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: button(foreground: c.onPrimary, background: c.primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: button(
          foreground: c.onSecondaryContainer,
          background: c.secondaryContainer,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button(foreground: c.onSurface, outlined: true),
      ),
      textButtonTheme: TextButtonThemeData(
        style: button(foreground: c.primary),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(AppSize.touch)),
          iconSize: const WidgetStatePropertyAll(AppSize.icon),
          shape: const WidgetStatePropertyAll(AppRadius.controlShape),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? BorderSide(color: c.primary, width: 2)
                : BorderSide.none,
          ),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return c.outline;
            return states.contains(WidgetState.selected) ? active : c.onSurface;
          }),
          overlayColor: overlay(c.primary),
          animationDuration: reduced ? Duration.zero : AppMotion.micro,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shadowColor: c.shadow,
        elevation: elevation,
        clipBehavior: Clip.antiAlias,
        shape: AppRadius.cardShape,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? c.surface
              : c.surfaceContainerLow,
        ),
        constraints: const BoxConstraints(minHeight: AppSize.button),
        prefixIconConstraints: const BoxConstraints(
          minHeight: AppSize.touch,
          minWidth: AppSize.touch,
        ),
        suffixIconConstraints: const BoxConstraints(
          minHeight: AppSize.touch,
          minWidth: AppSize.touch,
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        hintStyle: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
        labelStyle: WidgetStateTextStyle.resolveWith(
          (states) =>
              text.bodyLarge!.copyWith(color: fieldColor.resolve(states)),
        ),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) =>
              text.titleMedium!.copyWith(color: fieldColor.resolve(states)),
        ),
        errorStyle: text.bodySmall?.copyWith(
          color: theme.semantic.error.foreground,
        ),
        errorMaxLines: 3,
        prefixIconColor: fieldColor,
        suffixIconColor: fieldColor,
        border: outline(c.outline),
        enabledBorder: outline(c.outline),
        focusedBorder: outline(c.primary, 2),
        disabledBorder: outline(c.outlineVariant),
        errorBorder: outline(c.error),
        focusedErrorBorder: outline(c.error, 2),
      ),
      dividerTheme: DividerThemeData(
        color: c.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        shape: AppRadius.smallShape,
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return c.surfaceContainerHighest;
          }
          return states.contains(WidgetState.selected)
              ? c.primaryContainer
              : c.surface;
        }),
        side: controlSide,
        labelStyle: text.labelMedium!.copyWith(
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return muted;
            return states.contains(WidgetState.selected) ? active : c.onSurface;
          }),
        ),
        checkmarkColor: active,
        showCheckmark: true,
        elevation: AppElevation.flat,
        pressElevation: AppElevation.flat,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.flat,
        height: 72,
        indicatorColor: Colors.transparent,
        indicatorShape: AppRadius.controlShape,
        overlayColor: overlay(c.primary),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected)
                ? active
                : c.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? active
                : c.onSurfaceVariant,
            size: AppSize.icon,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceContainerHigh,
        modalBackgroundColor: c.surfaceContainerHigh,
        modalBarrierColor: c.scrim,
        constraints: const BoxConstraints(maxWidth: AppSize.maxContentWidth),
        surfaceTintColor: Colors.transparent,
        shape: AppRadius.sheetShape,
        showDragHandle: true,
        dragHandleColor: c.outline,
        clipBehavior: Clip.antiAlias,
        elevation: modal,
        modalElevation: modal,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surfaceContainerHigh,
        barrierColor: c.scrim,
        insetPadding: const EdgeInsets.all(AppSpacing.xl),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 400),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        elevation: modal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.onInverseSurface),
        actionTextColor: c.inversePrimary,
        shape: AppRadius.controlShape,
        elevation: elevation,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        circularTrackColor: c.surfaceContainerHighest,
        linearTrackColor: c.surfaceContainerHighest,
        linearMinHeight: AppSpacing.xxs,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? c.primary
              : c.surfaceContainerLow,
        ),
        trackOutlineColor: controlColor,
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? c.onPrimary
              : controlColor.resolve(states),
        ),
        overlayColor: overlay(c.primary),
      ),
      radioTheme: RadioThemeData(
        fillColor: controlColor,
        overlayColor: overlay(c.primary),
      ),
      checkboxTheme: CheckboxThemeData(
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(color: controlColor.resolve(states), width: 2),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.xxs),
        ),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? controlColor.resolve(states)
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(c.onPrimary),
        overlayColor: overlay(c.primary),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.onSurfaceVariant,
        textColor: c.onSurface,
        selectedColor: c.onSurface,
        selectedTileColor: c.surface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        horizontalTitleGap: AppSpacing.md,
        minLeadingWidth: AppSize.icon,
        minTileHeight: AppSpacing.section,
        minVerticalPadding: AppSpacing.sm,
      ),
    );
  }
}
