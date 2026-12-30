import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/core/assets/branding_assets.dart';
import 'package:trippulse/core/theme/trip_pulse_theme.dart';
import 'package:trippulse/shared/components.dart';

Widget _host(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? TripPulseTheme.light,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets(
    'button variants use Material press, keyboard and disabled states',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      var presses = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final variant in AppButtonVariant.values)
                AppButton(
                  label: variant.name,
                  variant: variant,
                  icon: Icons.add,
                  focusNode: variant == AppButtonVariant.primary ? focus : null,
                  onPressed: () => presses++,
                ),
              const AppButton(label: 'Disabled', onPressed: null),
            ],
          ),
        ),
      );
      for (final type in [
        FilledButton,
        ElevatedButton,
        OutlinedButton,
        TextButton,
      ]) {
        expect(
          tester.getSize(find.byType(type).first).height,
          greaterThanOrEqualTo(AppSize.button),
        );
      }
      final primary = find.text('primary');
      final pointer = await tester.startGesture(tester.getCenter(primary));
      await tester.pump(const Duration(milliseconds: 150));
      final ink = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(FilledButton).first,
          matching: find.byType(InkWell),
        ),
      );
      expect(ink.statesController!.value, contains(WidgetState.pressed));
      expect(presses, 0);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(presses, 1);
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disabled'));
      expect(presses, 2);
    },
  );

  testWidgets(
    'loading prevents repeated activation and preserves accessible labels',
    (tester) async {
      var calls = 0;
      Widget buttons(bool loading) => _host(
        Column(
          children: [
            AppButton(
              label: 'Save',
              onPressed: () => calls++,
              loading: loading,
            ),
            AppIconButton(
              icon: Icons.refresh,
              tooltip: 'Refresh',
              onPressed: () => calls++,
              loading: loading,
            ),
          ],
        ),
      );
      await tester.pumpWidget(buttons(true));
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      expect(find.bySemanticsLabel(RegExp('Loading')), findsWidgets);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Save'));
        await tester.tap(find.byTooltip('Refresh'));
        await tester.pump();
      }
      expect(calls, 0);
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
      await tester.pumpWidget(buttons(false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.tap(find.byTooltip('Refresh'));
      expect(calls, 2);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    },
  );

  testWidgets(
    'form validation replaces supporting text and accepts corrected input',
    (tester) async {
      final form = GlobalKey<FormState>();
      await tester.pumpWidget(
        _host(
          Form(
            key: form,
            child: AppTextField(
              label: 'Label',
              helperText: 'Use a short label',
              prefixIcon: const Icon(Icons.label_outline),
              suffixIcon: const Icon(Icons.edit_outlined),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
          ),
        ),
      );
      expect(find.text('Use a short label'), findsOneWidget);
      expect(form.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsOneWidget);
      expect(find.text('Use a short label'), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'Weekdays');
      expect(form.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    },
  );

  testWidgets('password visibility preserves input and resets when disabled', (
    tester,
  ) async {
    Widget password(bool enabled) => _host(
      AppTextField(
        label: 'Password',
        kind: AppFieldKind.password,
        enabled: enabled,
      ),
    );
    await tester.pumpWidget(password(true));
    EditableText input() =>
        tester.widget<EditableText>(find.byType(EditableText));
    expect(input().obscureText, isTrue);
    expect(input().enableSuggestions, isFalse);
    await tester.enterText(find.byType(TextFormField), 'Example');
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(input().obscureText, isFalse);
    expect(input().controller.text, 'Example');
    expect(find.byTooltip('Hide password'), findsOneWidget);
    await tester.pumpWidget(password(false));
    await tester.pumpAndSettle();
    expect(input().obscureText, isTrue);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
  });

  testWidgets(
    'search submits, clears and keeps caller-owned focus and controller usable',
    (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      final changes = <String>[];
      String? submitted;
      await tester.pumpWidget(
        _host(
          AppTextField(
            label: 'Find',
            kind: AppFieldKind.search,
            controller: controller,
            focusNode: focus,
            onChanged: changes.add,
            onSubmitted: (value) => submitted = value,
          ),
        ),
      );
      final clear = find.byTooltip('Clear search');
      expect(clear, findsNothing);
      await tester.enterText(find.byType(TextFormField), 'Weekend');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(submitted, 'Weekend');
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(changes, ['Weekend', '']);
      expect(focus.hasFocus, isTrue);
      expect(clear, findsNothing);
      controller.text = 'External edit';
      await tester.pump();
      expect(clear, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      controller.clear();
      focus.requestFocus();
    },
  );

  for (final theme in [TripPulseTheme.light, TripPulseTheme.dark]) {
    testWidgets(
      '${theme.brightness.name} badge and inline text use semantic foregrounds',
      (tester) async {
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                for (final status in AppStatus.values) ...[
                  AppStatusBadge(status: status, label: status.name),
                  AppInlineMessage('Message ${status.name}', status: status),
                ],
              ],
            ),
            theme: theme,
          ),
        );
        for (final status in AppStatus.values) {
          final tone = status.tone(theme.semantic);
          for (final label in [status.name, 'Message ${status.name}']) {
            expect(
              tester.widget<Text>(find.text(label)).style!.color,
              tone.onContainer,
            );
          }
          expect(find.byIcon(status.icon), findsNWidgets(2));
        }
      },
    );

    testWidgets(
      '${theme.brightness.name} official logo variants use untinted transparent assets',
      (tester) async {
        await tester.pumpWidget(
          _host(
            const Column(
              children: [AppLogo.wordmark(), AppLogo.mark(semanticLabel: null)],
            ),
            theme: theme,
          ),
        );
        for (final (asset, aspect) in [
          (BrandingAssets.transparentWordmark, 1429 / 326),
          (BrandingAssets.mark, 234 / 263),
        ]) {
          final logo = find.image(AssetImage(asset));
          final image = tester.widget<Image>(logo);
          expect(image.color, isNull);
          expect(image.fit, BoxFit.contain);
          expect(tester.getSize(logo).aspectRatio, closeTo(aspect, .001));
        }
        expect(find.bySemanticsLabel('TripPulse'), findsOneWidget);
        expect(find.byType(ColorFiltered), findsNothing);
      },
    );
  }

  testWidgets('error retry is optional and caller controlled', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            const AppStateView.empty(title: 'No items'),
            const AppStateView.offline(),
            AppStateView.error(title: 'Unavailable', onRetry: () => attempts++),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(attempts, 1);
    await tester.pumpWidget(
      _host(const AppStateView.error(title: 'Unavailable')),
    );
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets(
    'selected rows and validation remain accessible at 200% in a narrow body',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      addTearDown(tester.view.reset);
      final platform = tester.binding.platformDispatcher;
      platform.textScaleFactorTestValue = 2;
      addTearDown(platform.clearTextScaleFactorTestValue);
      var tapped = false;
      await tester.pumpWidget(
        _host(
          ScreenBody(
            children: [
              const AppSectionHeader('Appearance'),
              Card(
                child: AppSettingsRow(
                  icon: Icons.light_mode_outlined,
                  title: 'Use light mode',
                  subtitle: 'Keep this choice for the session.',
                  selected: true,
                  onTap: () => tapped = true,
                ),
              ),
              const AppTextField(label: 'Label', errorText: 'Already in use'),
              const AppInlineMessage('Choose a different label and try again.'),
              AppButton(
                label: 'Try a different label',
                icon: Icons.edit,
                onPressed: () {},
              ),
            ],
          ),
          theme: TripPulseTheme.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Appearance')),
        isSemantics(isHeader: true),
      );
      expect(
        tester.getSemantics(find.byType(ListTile)),
        isSemantics(isSelected: true),
      );
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.tap(find.text('Use light mode'));
      expect(tapped, isTrue);
      expect(find.text('Already in use'), findsOneWidget);
      final action = find.text('Try a different label');
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      expect(action.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final accessible in [true, false]) {
    testWidgets(
      'reduced motion uses static loading and immediate selection (accessibleNavigation = $accessible)',
      (tester) async {
        final platform = tester.binding.platformDispatcher;
        platform.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
          accessibleNavigation: accessible,
          disableAnimations: !accessible,
        );
        addTearDown(platform.clearAccessibilityFeaturesTestValue);
        var selected = false;
        await tester.pumpWidget(
          _host(
            StatefulBuilder(
              builder: (context, update) => Column(
                children: [
                  const AppStateView.loading(title: 'Checking'),
                  AppSelectionChip(
                    label: 'Select',
                    selected: selected,
                    onSelected: (v) => update(() => selected = v),
                  ),
                ],
              ),
            ),
            theme: TripPulseTheme.reducedDark,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
        expect(
          tester.getSemantics(find.text('Checking')),
          isSemantics(isLiveRegion: true),
        );
        await tester.tap(find.text('Select'));
        await tester.pump();
        final chip = tester.widget<FilterChip>(find.byType(FilterChip));
        expect(chip.selected, isTrue);
        expect(
          chip.chipAnimationStyle!.selectAnimation!.duration,
          Duration.zero,
        );
      },
    );
  }
}
