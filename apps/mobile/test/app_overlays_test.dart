import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/core/theme/trip_pulse_theme.dart';
import 'package:trippulse/shared/components.dart';

Future<BuildContext> _mount(WidgetTester tester, {bool reduced = false}) async {
  if (reduced) {
    final platform = tester.binding.platformDispatcher;
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      accessibleNavigation: true,
    );
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: reduced ? TripPulseTheme.reducedDark : TripPulseTheme.light,
      home: const Scaffold(body: SizedBox()),
    ),
  );
  return tester.element(find.byType(Scaffold));
}

void main() {
  testWidgets('only the explicit confirmation action returns true', (
    tester,
  ) async {
    final context = await _mount(tester);
    for (final action in ['Cancel', 'Dismiss', 'Back', 'Reset']) {
      final answer = showAppConfirmation(
        context,
        title: 'Reset?',
        message: 'This clears the preview.',
        confirmLabel: 'Reset',
      );
      await tester.pumpAndSettle();
      switch (action) {
        case 'Dismiss':
          await tester.tapAt(const Offset(8, 8));
        case 'Back':
          await tester.binding.handlePopRoute();
        default:
          await tester.tap(find.text(action));
      }
      await tester.pumpAndSettle();
      expect(await answer, action == 'Reset');
      expect(find.byType(AlertDialog), findsNothing);
    }
  });

  testWidgets(
    'reduced motion dialogs and sheets return typed results without transitions',
    (tester) async {
      final context = await _mount(tester, reduced: true);
      final answer = showAppDialog<int>(
        context,
        title: 'Choose',
        content: const Text('Use this value?'),
        actions: (dialog) => [
          AppButton(label: 'Accept', onPressed: () => Navigator.pop(dialog, 1)),
        ],
      );
      await tester.pumpAndSettle();
      Duration duration(String label) =>
          ModalRoute.of(tester.element(find.text(label)))!.transitionDuration;
      expect(duration('Accept'), Duration.zero);
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(await answer, 1);
      final result = showAppBottomSheet<String>(
        context,
        builder: (sheet) => AppButton(
          label: 'Finish',
          onPressed: () => Navigator.pop(sheet, 'done'),
        ),
      );
      await tester.pumpAndSettle();
      expect(duration('Finish'), Duration.zero);
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(await result, 'done');
    },
  );

  testWidgets('snackbar action is operable with accessible navigation', (
    tester,
  ) async {
    final context = await _mount(tester, reduced: true);
    var restored = false;
    final bar = showAppSnackBar(
      context,
      'Removed',
      action: SnackBarAction(label: 'Undo', onPressed: () => restored = true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(restored, isTrue);
    expect(await bar.closed, SnackBarClosedReason.action);
  });
}
