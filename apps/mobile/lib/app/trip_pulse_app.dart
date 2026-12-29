import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/trip_pulse_theme.dart';
import '../features/settings/theme_mode_controller.dart';
import 'router.dart';

class TripPulseApp extends ConsumerWidget {
  const TripPulseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'TripPulse',
      debugShowCheckedModeBanner: false,
      theme: TripPulseTheme.light,
      darkTheme: TripPulseTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
