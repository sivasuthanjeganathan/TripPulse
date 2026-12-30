import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/trip_pulse_theme.dart';
import '../../shared/components.dart';
import 'theme_mode_controller.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Appearance')),
      body: ScreenBody(
        children: [
          AppSectionHeader(
            'Theme',
            style: theme.textTheme.headlineLarge,
            description: 'TripPulse follows your device on each new launch.',
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Column(
              children: [
                for (final option in ThemeMode.values)
                  AppSettingsRow(
                    divider: option != ThemeMode.system,
                    icon: switch (option) {
                      ThemeMode.system => Icons.phone_android_rounded,
                      ThemeMode.light => Icons.light_mode_outlined,
                      ThemeMode.dark => Icons.dark_mode_outlined,
                    },
                    title: switch (option) {
                      ThemeMode.system => 'Use device setting',
                      ThemeMode.light => 'Light',
                      ThemeMode.dark => 'Dark',
                    },
                    selected: mode == option,
                    onTap: () =>
                        ref.read(themeModeProvider.notifier).select(option),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
