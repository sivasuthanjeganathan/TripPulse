import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/app/startup/branding_frame.dart';
import 'package:trippulse/app/startup/startup_branding.dart';
import 'package:trippulse/app/trip_pulse_app.dart';
import 'package:trippulse/core/assets/branding_assets.dart';
import 'package:trippulse/features/dashboard/dashboard_screen.dart';
import 'package:trippulse/main.dart' as app;

const _channel = MethodChannel('lk.trippulse.app/startup');
const _app = ProviderScope(child: StartupBranding(child: TripPulseApp()));

List<String> _recordStartupCalls(
  WidgetTester tester, {
  Future<Object?>? measure,
  Future<Object?>? release,
}) {
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    calls.add(call.method);
    return call.method == 'measure' ? measure : release;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  return calls;
}

void _expectDashboard(WidgetTester tester) {
  expect(tester.binding.sendFramesToEngine, isTrue);
  expect(find.byType(BrandingOverlay), findsNothing);
  expect(find.byTooltip('Appearance').hitTestable(), findsOneWidget);
}

Future<void> _warmAssets(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  final context = tester.element(find.byType(SizedBox));
  await tester.runAsync(() async {
    await Future.wait([
      precacheImage(const AssetImage(BrandingAssets.mark), context),
      precacheImage(
        const AssetImage(BrandingAssets.wordmarkRemainder),
        context,
      ),
    ]);
  });
}

Future<ui.Image> _decode(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(Uint8List.sublistView(data));
  addTearDown(codec.dispose);
  final image = (await codec.getNextFrame()).image;
  addTearDown(image.dispose);
  return image;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'exact source offsets reconstruct the transparent wordmark in Flutter',
    () async {
      final mark = await _decode(BrandingAssets.mark);
      final letters = await _decode(BrandingAssets.wordmarkRemainder);
      final reference = await _decode(BrandingAssets.transparentWordmark);
      final frame = BrandingFrame.at(
        size: const Size(360 / .74, 640),
        padding: EdgeInsets.zero,
        progress: 700 / 950,
      );
      final s = 360 / 1429;
      final origin = frame.mark.topLeft - Offset(0, 9 * s);
      final offset = (frame.remainder.topLeft - origin) / s;
      expect(offset.dx, closeTo(171, 1e-9));
      expect(offset.dy, closeTo(0, 1e-9));
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImage(mark, const Offset(0, 9), Paint());
      canvas.drawImage(letters, offset, Paint());
      final picture = recorder.endRecording();
      addTearDown(picture.dispose);
      final combined = await picture.toImage(1429, 326);
      addTearDown(combined.dispose);
      final actual = await combined.toByteData();
      final expected = await reference.toByteData();
      expect(
        Uint8List.sublistView(actual!),
        orderedEquals(Uint8List.sublistView(expected!)),
      );
    },
  );

  test('wordmark remains proportional and centered inside safe insets', () {
    const padding = EdgeInsets.fromLTRB(32, 28, 8, 16);
    for (final size in const [
      Size(320, 480),
      Size(412, 915),
      Size(915, 412),
      Size(1200, 800),
    ]) {
      final frame = BrandingFrame.at(
        size: size,
        padding: padding,
        progress: 650 / 950,
      );
      final safe = padding.deflateRect(Offset.zero & size);
      final word = frame.mark.expandToInclude(frame.remainder);
      final s = word.width / 1429;
      expect(word.center.dx, closeTo(safe.center.dx, .001));
      expect(word.center.dy, closeTo(safe.center.dy, .001));
      expect(word.width, lessThanOrEqualTo(safe.width * .74 + .001));
      expect(word.height, closeTo(326 * s, .001));
      expect(frame.mark.width, closeTo(234 * s, .001));
      expect(frame.mark.height, closeTo(263 * s, .001));
      expect(frame.mark.top, closeTo(word.top + 9 * s, .001));
      expect(frame.remainder.left, closeTo(word.left + 171 * s, .001));
      expect(frame.remainder.width, closeTo(1258 * s, .001));
    }
  });

  testWidgets(
    'matches native bounds, reveals the wordmark, then uncovers the original router once',
    (tester) async {
      await _warmAssets(tester);
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(800, 1600);
      addTearDown(tester.view.reset);
      final calls = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(_channel, (call) async {
        calls.add(call.method);
        return call.method == 'measure' ? <double>[394, 788, 184] : null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
      await tester.pumpWidget(_app);
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
      BrandingFrame current() =>
          tester.widget<BrandingOverlay>(find.byType(BrandingOverlay)).frame;
      expect(calls, ['measure', 'release']);
      expect(
        current().mark,
        BrandingFrame.centeredMark(const Offset(197, 394), 92),
      );
      expect(current().reveal, 0);
      final dashboard = tester.element(find.byType(DashboardScreen));
      final appearance = find.byTooltip('Appearance').hitTestable();
      expect(appearance, findsNothing);
      await tester.pump(const Duration(milliseconds: 150));
      expect(current().mark.width, inExclusiveRange(49, 92));
      await tester.pump(const Duration(milliseconds: 250));
      expect(current().reveal, inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 250));
      expect(current().reveal, 1);
      expect(current().opacity, 1);
      await tester.pump(const Duration(milliseconds: 200));
      expect(current().opacity, inExclusiveRange(0, 1));
      expect(current().inkOpacity, lessThan(current().opacity));
      await tester.pump(const Duration(milliseconds: 99));
      expect(current().opacity, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 1));
      expect(current().opacity, 0);
      // The controller completes on the first tick past its 950 ms duration.
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      _expectDashboard(tester);
      expect(tester.element(find.byType(DashboardScreen)), same(dashboard));
      await tester.tap(appearance);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.byType(BrandingOverlay), findsNothing);
      expect(appearance, findsOneWidget);
      expect(calls, ['measure', 'release']);
    },
  );

  testWidgets(
    'Android zero-scale argument bypasses branding before MediaQuery reports it',
    (tester) async {
      final calls = _recordStartupCalls(tester);
      app.main(const ['trippulse.reduceMotion']);
      await tester.pump();
      await tester.pump();
      _expectDashboard(tester);
      expect(find.byType(StartupBranding), findsNothing);
      // Android retains ownership of the splash in this path.
      expect(calls, isEmpty);
    },
  );

  for (final feature in ['disableAnimations', 'accessibleNavigation']) {
    testWidgets('cold $feature releases once without waiting for a reply', (
      tester,
    ) async {
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: feature == 'disableAnimations',
        accessibleNavigation: feature == 'accessibleNavigation',
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final reply = Completer<Object?>();
      final calls = _recordStartupCalls(tester, release: reply.future);
      await tester.pumpWidget(_app);
      await tester.pump();
      _expectDashboard(tester);
      expect(calls, ['release']);
      platform.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      _expectDashboard(tester);
      await tester.pumpWidget(const SizedBox());
      reply.complete();
      await tester.pump();
      expect(calls, ['release']);
    });
  }

  testWidgets(
    'reduced motion unlocks the deferred first frame during asset loading',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      final calls = _recordStartupCalls(tester);
      await tester.pumpWidget(
        DefaultAssetBundle(bundle: _StalledBundle(), child: _app),
      );
      expect(tester.binding.sendFramesToEngine, isFalse);
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pump();
      _expectDashboard(tester);
      expect(calls, ['release']);
      await tester.pump(const Duration(seconds: 3));
      _expectDashboard(tester);
      expect(calls, ['release']);
    },
  );

  for (final pending in [true, false]) {
    final phase = pending ? 'during native measurement' : 'mid-animation';
    testWidgets('reduced motion $phase finishes once and ignores late work', (
      tester,
    ) async {
      await _warmAssets(tester);
      final measure = Completer<Object?>();
      final calls = _recordStartupCalls(tester, measure: measure.future);
      if (!pending) measure.complete(null);
      await tester.pumpWidget(_app);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(BrandingOverlay), findsOneWidget);
      expect(calls, pending ? ['measure'] : ['measure', 'release']);
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pump();
      _expectDashboard(tester);
      expect(calls, ['measure', 'release']);
      if (pending) measure.complete(<double>[400, 300, 192]);
      await tester.pumpAndSettle();
      _expectDashboard(tester);
      expect(calls, ['measure', 'release']);
    });
  }

  testWidgets('a muted ticker and absent channel cannot keep branding up', (
    tester,
  ) async {
    await _warmAssets(tester);
    await tester.pumpWidget(const TickerMode(enabled: false, child: _app));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(BrandingOverlay), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    _expectDashboard(tester);
  });

  testWidgets('a missing exit callback falls back without losing a deep link', (
    tester,
  ) async {
    await _warmAssets(tester);
    final platform = tester.binding.platformDispatcher;
    platform.defaultRouteNameTestValue = '/appearance';
    addTearDown(platform.clearDefaultRouteNameTestValue);
    final calls = _recordStartupCalls(
      tester,
      measure: Completer<Object?>().future,
    );
    await tester.pumpWidget(_app);
    await tester.pump();
    await tester.pump();
    final first = tester
        .widget<BrandingOverlay>(find.byType(BrandingOverlay))
        .frame;
    expect(first.mark.center, const Offset(400, 300));
    expect(first.mark.width, 96);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(calls, ['measure', 'release']);
    expect(find.text('Use device setting'), findsOneWidget);
    expect(find.byType(BrandingOverlay), findsNothing);
  });

  testWidgets('missing assets bypass branding and release the first frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(bundle: _MissingBundle(), child: _app),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Appearance').hitTestable(), findsOneWidget);
    expect(tester.binding.sendFramesToEngine, isTrue);
  });

  testWidgets('a stalled asset bundle cannot trap the app behind startup', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(bundle: _StalledBundle(), child: _app),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Appearance').hitTestable(), findsOneWidget);
    expect(tester.binding.sendFramesToEngine, isTrue);
  });
}

class _StalledBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => Completer<ByteData>().future;
}

class _MissingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => throw StateError('Missing $key');
}
