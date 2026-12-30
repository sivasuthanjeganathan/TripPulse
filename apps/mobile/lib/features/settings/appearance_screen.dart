import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/trip_pulse_theme.dart';
import '../../shared/screen_body.dart';
import 'theme_mode_controller.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Appearance')),
      body: ScreenBody(
        children: [
          Semantics(
            header: true,
            child: Text('Theme', style: theme.textTheme.headlineLarge),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'TripPulse follows your device on each new launch.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Column(
              children: [
                for (final option in ThemeMode.values) ...[
                  if (option != ThemeMode.system)
                    const Divider(
                      indent: AppSpacing.md + AppSize.icon + AppSpacing.md,
                    ),
                  ListTile(
                    leading: Icon(switch (option) {
                      ThemeMode.system => Icons.phone_android_rounded,
                      ThemeMode.light => Icons.light_mode_outlined,
                      ThemeMode.dark => Icons.dark_mode_outlined,
                    }, color: colors.onSurfaceVariant),
                    title: Text(switch (option) {
                      ThemeMode.system => 'Use device setting',
                      ThemeMode.light => 'Light',
                      ThemeMode.dark => 'Dark',
                    }),
                    selected: mode == option,
                    trailing: mode == option
                        ? Icon(Icons.check_rounded, color: colors.primary)
                        : null,
                    onTap: () =>
                        ref.read(themeModeProvider.notifier).select(option),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
