import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/app/trip_pulse_app.dart';
import 'package:trippulse/shared/app_logo.dart';

import 'support/design_system_showcase.dart';

const _capture = bool.fromEnvironment('CAPTURE_DESIGN_SYSTEM');

Future<void> _loadFonts() async {
  for (final (family, path) in [
    ('Inter', 'assets/fonts/inter/InterVariable.ttf'),
    ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
  ]) {
    final loader = FontLoader(family)..addFont(rootBundle.load(path));
    await loader.load();
  }
}

void _expectActionOnlyHeader(WidgetTester tester, String tooltip) {
  final header = find.byType(AppBar);
  final bar = tester.widget<AppBar>(header);
  expect(bar.leading, isNull);
  expect(bar.title, isNull);
  expect(bar.actions, hasLength(1));
  expect(
    find
        .descendant(of: header, matching: find.byTooltip(tooltip))
        .hitTestable(),
    findsOneWidget,
  );
}

Future<void> _snapshot(
  WidgetTester tester,
  GlobalKey key,
  String name, {
  Rect? bounds,
}) async {
  if (!_capture) return;
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final layer = boundary.debugLayer! as OffsetLayer;
    final image = await layer.toImage(
      bounds ?? Offset.zero & boundary.size,
      pixelRatio: 2,
    );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('../../docs/design-system/trippulse_$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(Uint8List.sublistView(data!));
    } finally {
      image.dispose();
    }
  });
}

// The catalog deliberately contains continuously animated progress indicators.
// Advance finite Material transitions without waiting for those spinners to stop.
Future<void> _pumpShowcase(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  for (final brightness in Brightness.values) {
    testWidgets(
      '${brightness.name} dashboard, settings and showcase use the real fonts',
      (tester) async {
        final previousShadows = debugDisableShadows;
        try {
          debugDisableShadows = false;
          final platform = tester.binding.platformDispatcher;
          platform.platformBrightnessTestValue = brightness;
          addTearDown(platform.clearPlatformBrightnessTestValue);
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(412, 892);
          addTearDown(tester.view.reset);
          final key = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: const ProviderScope(child: TripPulseApp()),
            ),
          );
          await tester.pumpAndSettle();
          _expectActionOnlyHeader(tester, 'Appearance');
          await _snapshot(tester, key, 'dashboard_${brightness.name}');
          await _snapshot(
            tester,
            key,
            'header_${brightness.name}',
            bounds: tester.getRect(find.byType(AppBar)),
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await tester.tap(find.byTooltip('Appearance'));
          await tester.pumpAndSettle();
          await _snapshot(tester, key, 'appearance_${brightness.name}');
          expect(find.text('Use device setting'), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: ShowcaseApp(
                initialMode: brightness == Brightness.dark
                    ? ThemeMode.dark
                    : ThemeMode.light,
              ),
            ),
          );
          await _pumpShowcase(tester);
          final scroll = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          // Expand just the test viewport to capture the entire scrollable catalog.
          tester.view.physicalSize = Size(
            412,
            892 + scroll.position.maxScrollExtent.ceilToDouble(),
          );
          await _pumpShowcase(tester);
          expect(scroll.position.maxScrollExtent, 0);
          final chip = tester.renderObject<RenderParagraph>(find.text('Coast'));
          expect(chip.text.style?.fontFamily, 'Inter');
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          for (final type in [
            FilledButton,
            ElevatedButton,
            OutlinedButton,
            TextButton,
          ]) {
            expect(
              tester.getSize(find.byType(type).first).height,
              greaterThanOrEqualTo(52),
            );
          }
          _expectActionOnlyHeader(tester, 'Toggle theme');
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          final search = find.widgetWithText(TextFormField, 'Search');
          await tester.showKeyboard(search);
          await _pumpShowcase(tester);
          final editor = find.descendant(
            of: search,
            matching: find.byType(EditableText),
          );
          expect(
            tester.widget<EditableText>(editor).focusNode.hasFocus,
            isTrue,
          );
          // Capture the arc mid-cycle, when the indeterminate state is clear.
          await tester.pump(const Duration(milliseconds: 550));
          await _snapshot(tester, key, 'design_system_${brightness.name}');
          FocusManager.instance.primaryFocus?.unfocus();
          tester.view.physicalSize = const Size(412, 892);
          await _pumpShowcase(tester);
          for (final (button, title) in [
            ('Dialog', 'Reset filters?'),
            ('Sheet', 'Preview theme'),
          ]) {
            await tester.ensureVisible(find.text('Buttons'));
            await _pumpShowcase(tester);
            await tester.tap(find.text(button));
            await _pumpShowcase(tester);
            expect(find.text(title), findsOneWidget);
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await _snapshot(
              tester,
              key,
              '${button.toLowerCase()}_${brightness.name}',
            );
            expect(find.text('Cancel').hitTestable(), findsOneWidget);
            await tester.tap(find.text('Cancel'));
            await _pumpShowcase(tester);
          }
          await tester.tap(find.byTooltip('Toggle theme'));
          await _pumpShowcase(tester);
          expect(
            Theme.of(tester.element(find.byType(Scaffold))).brightness,
            isNot(brightness),
          );
        } finally {
          debugDisableShadows = previousShadows;
        }
      },
    );
  }

  testWidgets(
    'preview actions remain reachable with large type, insets and reduced motion',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      final platform = tester.binding.platformDispatcher;
      platform.textScaleFactorTestValue = 2;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearTextScaleFactorTestValue);
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(const ShowcaseApp());
      await tester.pumpAndSettle();
      Future<void> tapLabel(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(find.byType(AppLogo), findsNothing);
      await tapLabel('About');
      expect(find.byType(AppLogo), findsNWidgets(2));
      await tapLabel('Close');
      expect(find.byType(AppLogo), findsNothing);
      await tapLabel('Dialog');
      await tapLabel('Reset');
      expect(
        tester.widget<FilterChip>(find.byType(FilterChip).first).selected,
        isFalse,
      );
      await tapLabel('Sheet');
      await tapLabel('Dark');
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      await tester.pumpAndSettle();
      await tapLabel('Apply theme');
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('Preview theme'), findsNothing);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(320, 480),
    const Size(780, 360),
    const Size(768, 1024),
  ]) {
    testWidgets('dashboard and appearance scroll safely at 200% on $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final platform = tester.binding.platformDispatcher;
      platform.textScaleFactorTestValue = 2;
      addTearDown(platform.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const ProviderScope(child: TripPulseApp()));
      await tester.pumpAndSettle();
      final notice = find.textContaining('unavailable');
      await tester.ensureVisible(notice);
      expect(MediaQuery.textScalerOf(tester.element(notice)).scale(16), 32);
      expect(tester.getSize(find.byType(Card)).width, lessThanOrEqualTo(600));
      await tester.tap(find.byTooltip('Appearance'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );
      await tester.ensureVisible(find.textContaining('each new launch'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
