import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/core/theme/trip_pulse_theme.dart';

void main() {
  test('both themes use Material 3 and the dashboard palette', () {
    final light = TripPulseTheme.light;
    final dark = TripPulseTheme.dark;

    expect(light.useMaterial3, isTrue);
    expect(light.brightness, Brightness.light);
    expect(light.colorScheme.primary, const Color(0xFF2563EB));
    expect(dark.useMaterial3, isTrue);
    expect(dark.brightness, Brightness.dark);
    expect(dark.colorScheme.primary, const Color(0xFF83ACFF));
  });
}
