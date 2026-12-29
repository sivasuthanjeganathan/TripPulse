import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/screen_body.dart';
import 'theme_mode_controller.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ScreenBody(
        children: [
          Text('Theme', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final option in ThemeMode.values)
                  ListTile(
                    leading: Icon(switch (option) {
                      ThemeMode.system => Icons.phone_android,
                      ThemeMode.light => Icons.light_mode_outlined,
                      ThemeMode.dark => Icons.dark_mode_outlined,
                    }),
                    title: Text(switch (option) {
                      ThemeMode.system => 'Use device setting',
                      ThemeMode.light => 'Light',
                      ThemeMode.dark => 'Dark',
                    }),
                    selected: mode == option,
                    trailing: mode == option ? const Icon(Icons.check) : null,
                    onTap: () =>
                        ref.read(themeModeProvider.notifier).select(option),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('TripPulse uses your device setting on each new launch.'),
        ],
      ),
    );
  }
}
