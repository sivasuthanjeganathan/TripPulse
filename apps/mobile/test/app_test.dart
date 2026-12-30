import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/app/trip_pulse_app.dart';

void main() {
  testWidgets('shows the limits of the build on first launch', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TripPulseApp()));
    await tester.pumpAndSettle();
    expect(find.text('A little further,\ntogether.'), findsOneWidget);
    expect(find.bySemanticsLabel('TripPulse'), findsNothing);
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
    expect(find.byTooltip('Appearance').hitTestable(), findsOneWidget);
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

  testWidgets(
    'theme choice survives navigation but resets in a new app session',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.platformBrightnessTestValue = Brightness.light;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      const app = ProviderScope(child: TripPulseApp());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      Brightness current() =>
          Theme.of(tester.element(find.byType(Scaffold))).brightness;
      expect(current(), Brightness.dark);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(current(), Brightness.light);
      platform.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(current(), Brightness.dark);
    },
  );

  testWidgets(
    'keyboard opens Appearance and reduced motion skips route and theme transitions',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(const ProviderScope(child: TripPulseApp()));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final option = find.text('Dark');
      final route = ModalRoute.of(tester.element(option))!;
      expect(route.transitionDuration, Duration.zero);
      expect(
        tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .themeAnimationDuration,
        Duration.zero,
      );
      await tester.tap(option);
      await tester.pump();
      expect(Theme.of(tester.element(option)).brightness, Brightness.dark);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Appearance').hitTestable(), findsOneWidget);
    },
  );
}
