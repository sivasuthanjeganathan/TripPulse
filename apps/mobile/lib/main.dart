import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/startup/startup_branding.dart';
import 'app/trip_pulse_app.dart';

void main([List<String> arguments = const []]) {
  // Android can know that motion is disabled before the first MediaQuery.
  const app = TripPulseApp();
  runApp(
    ProviderScope(
      child: arguments.contains('trippulse.reduceMotion')
          ? app
          : const StartupBranding(child: app),
    ),
  );
}
