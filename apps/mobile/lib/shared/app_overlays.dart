import 'package:material_ui/material_ui.dart';

import '../core/theme/app_tokens.dart';
import 'app_button.dart';

/// Scroll the title and content together, leaving actions reachable.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required String title,
  required Widget content,
  required List<Widget> Function(BuildContext) actions,
}) => showDialog<T>(
  context: context,
  animationStyle: AppMotion.reduced(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (dialogContext) => AlertDialog(
    scrollable: true,
    title: Text(title),
    content: content,
    actions: actions(dialogContext),
  ),
);

/// Only explicit confirmation returns true. Cancel, back and barrier taps return false.
Future<bool> showAppConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
}) async {
  final result = await showAppDialog<bool>(
    context,
    title: title,
    content: Text(message),
    actions: (dialogContext) => [
      AppButton(
        label: cancelLabel,
        variant: AppButtonVariant.text,
        onPressed: () => Navigator.pop(dialogContext, false),
      ),
      AppButton(
        label: confirmLabel,
        onPressed: () => Navigator.pop(dialogContext, true),
      ),
    ],
  );
  return result ?? false;
}

/// The sheet owns scrolling and keyboard insets. Supply shrink-wrapped content.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  sheetAnimationStyle: AppMotion.reduced(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Builder(builder: builder),
      ),
    ),
  ),
);
