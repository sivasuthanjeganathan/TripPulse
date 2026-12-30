import 'package:material_ui/material_ui.dart';

import '../core/theme/trip_pulse_theme.dart';

/// Use a plain [Card] for edge-to-edge media or rows with their own padding.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.card),
      child: child,
    ),
  );
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.title, {super.key, this.description, this.style});

  final String title;
  final String? description;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: style ?? theme.textTheme.titleLarge),
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            description!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// A selectable settings row. The owner supplies the current selection.
class AppSettingsRow extends StatelessWidget {
  const AppSettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.divider = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected, divider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (divider)
          const Divider(indent: AppSpacing.md + AppSize.icon + AppSpacing.md),
        ListTile(
          leading: Icon(icon, color: colors.onSurfaceVariant),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
          enabled: onTap != null,
          selected: selected,
          trailing: selected
              ? Icon(Icons.check_rounded, color: colors.primary)
              : null,
          onTap: onTap,
        ),
      ],
    );
  }
}

class AppSelectionChip extends StatelessWidget {
  const AppSelectionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  static final _noMotion = ChipAnimationStyle(
    enableAnimation: AnimationStyle.noAnimation,
    selectAnimation: AnimationStyle.noAnimation,
    avatarDrawerAnimation: AnimationStyle.noAnimation,
  );

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
    chipAnimationStyle: AppMotion.reduced(context) ? _noMotion : null,
  );
}
