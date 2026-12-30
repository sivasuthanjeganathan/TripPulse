import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/trip_pulse_theme.dart';
import '../features/settings/theme_mode_controller.dart';
import 'router.dart';

class TripPulseApp extends ConsumerWidget {
  const TripPulseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduced = AppMotion.reduced(context);
    return MaterialApp.router(
      title: 'TripPulse',
      debugShowCheckedModeBanner: false,
      theme: reduced ? TripPulseTheme.reducedLight : TripPulseTheme.light,
      darkTheme: reduced ? TripPulseTheme.reducedDark : TripPulseTheme.dark,
      themeAnimationDuration: reduced ? Duration.zero : AppMotion.component,
      themeAnimationCurve: AppMotion.standard,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
