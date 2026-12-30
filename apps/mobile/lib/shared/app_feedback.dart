import 'package:material_ui/material_ui.dart';

import '../core/theme/trip_pulse_theme.dart';
import 'app_button.dart';
import 'app_loading_indicator.dart';

enum AppStatus {
  success(Icons.check_circle_outline),
  error(Icons.error_outline),
  warning(Icons.warning_amber_rounded),
  info(Icons.info_outline),
  neutral(Icons.remove_circle_outline);

  const AppStatus(this.icon);
  final IconData icon;

  SemanticTone tone(AppSemanticColors colors) => switch (this) {
    success => colors.success,
    error => colors.error,
    warning => colors.warning,
    info => colors.info,
    neutral => colors.neutral,
  };
}

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({super.key, required this.status, required this.label});
  final AppStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = status.tone(theme.semantic);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.container,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: AppSize.iconSmall, color: tone.onContainer),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tone.onContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppInlineMessage extends StatelessWidget {
  const AppInlineMessage(
    this.message, {
    super.key,
    this.status = AppStatus.info,
    this.liveRegion = false,
  });
  final String message;
  final AppStatus status;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = status.tone(theme.semantic);
    return Semantics(
      liveRegion: liveRegion,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(status.icon, color: tone.onContainer),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tone.onContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Place inside a scrollable body so the content can grow with system type.
class AppStateView extends StatelessWidget {
  const AppStateView.loading({super.key, this.title = 'Loading…'})
    : _status = null,
      message = null,
      onRetry = null;

  const AppStateView.empty({super.key, required this.title, this.message})
    : _status = AppStatus.neutral,
      onRetry = null;

  const AppStateView.error({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
  }) : _status = AppStatus.error;

  const AppStateView.offline({
    super.key,
    this.title = 'You’re offline',
    this.message,
    this.onRetry,
  }) : _status = AppStatus.warning;

  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final AppStatus? _status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _status;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == null)
            const AppLoadingIndicator(label: null)
          else
            Icon(
              switch (status) {
                AppStatus.warning => Icons.wifi_off_rounded,
                AppStatus.neutral => Icons.inbox_outlined,
                _ => status.icon,
              },
              color: status.tone(theme.semantic).foreground,
              size: AppSize.iconLarge,
            ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: status != AppStatus.neutral,
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Retry',
              variant: AppButtonVariant.outlined,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) => ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message), action: action),
  snackBarAnimationStyle: AppMotion.reduced(context)
      ? AnimationStyle.noAnimation
      : null,
);
