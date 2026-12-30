import 'package:material_ui/material_ui.dart';

import '../core/theme/app_tokens.dart';
import 'app_loading_indicator.dart';

enum AppButtonVariant { primary, secondary, outlined, text }

/// The caller owns the operation and supplies its current loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton.icon,
      AppButtonVariant.secondary => ElevatedButton.icon,
      AppButtonVariant.outlined => OutlinedButton.icon,
      AppButtonVariant.text => TextButton.icon,
    };
    return button(
      onPressed: loading ? null : onPressed,
      focusNode: focusNode,
      icon: loading
          ? const AppLoadingIndicator(size: AppSize.iconCompact)
          : icon == null
          ? null
          : Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.loading = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: loading ? null : onPressed,
    icon: loading
        ? const AppLoadingIndicator(size: AppSize.iconCompact)
        : Icon(icon),
  );
}
