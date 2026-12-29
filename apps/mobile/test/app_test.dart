import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/app/trip_pulse_app.dart';

void main() {
  testWidgets('shows the limits of the build on first launch', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TripPulseApp()));
    await tester.pumpAndSettle();
    expect(find.text('TripPulse'), findsOneWidget);
    expect(find.textContaining('unavailable'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('appearance follows the device until overridden', (tester) async {
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpWidget(const ProviderScope(child: TripPulseApp()));
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;

    expect(brightness(), Brightness.dark);
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('TripPulse'), findsOneWidget);
    expect(brightness(), Brightness.light);

    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use device setting'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });

  testWidgets('small windows can scroll with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final platform = tester.binding.platformDispatcher;
    platform.textScaleFactorTestValue = 2;
    addTearDown(platform.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const ProviderScope(child: TripPulseApp()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('unavailable'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
