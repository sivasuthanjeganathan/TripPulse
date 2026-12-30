// Run with flutter run -t test/support/design_system_showcase.dart.
// This entry point is isolated from the production router and application.
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/core/theme/trip_pulse_theme.dart';
import 'package:trippulse/shared/components.dart';

void main() => runApp(const ShowcaseApp());

class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({super.key, this.initialMode = ThemeMode.light});
  final ThemeMode initialMode;

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  late ThemeMode mode = widget.initialMode;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: reduced ? TripPulseTheme.reducedLight : TripPulseTheme.light,
      darkTheme: reduced ? TripPulseTheme.reducedDark : TripPulseTheme.dark,
      themeAnimationDuration: AppMotion.duration(context, AppMotion.component),
      themeAnimationCurve: AppMotion.standard,
      home: _Showcase(
        toggle: () => setState(
          () =>
              mode = mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
    );
  }
}

class _Showcase extends StatefulWidget {
  const _Showcase({required this.toggle});
  final VoidCallback toggle;

  @override
  State<_Showcase> createState() => _ShowcaseState();
}

class _ShowcaseState extends State<_Showcase> {
  bool coast = true, hills = false, checked = true, enabled = true;
  int destination = 0;

  Future<void> _dialog() async {
    final reset = await showAppConfirmation(
      context,
      title: 'Reset filters?',
      message: 'This will clear your landscape selections in the preview.',
      confirmLabel: 'Reset',
    );
    if (mounted && reset) {
      setState(() {
        coast = false;
        hills = false;
      });
    }
  }

  void _about() {
    showAppDialog<void>(
      context,
      title: 'About this preview',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppPalette.porcelain.canvas,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  AppLogo.mark(semanticLabel: null),
                  AppLogo.wordmark(),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'These examples use the same components and themes as the app. Changes stay in this preview.',
          ),
        ],
      ),
      actions: (context) => [
        AppButton(label: 'Close', onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  Future<void> _sheet() async {
    final current = Theme.of(context).brightness;
    var choice = current;
    final result = await showAppBottomSheet<Brightness>(
      context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(
              'Preview theme',
              style: Theme.of(context).textTheme.headlineMedium,
              description: 'This choice only affects the design preview.',
            ),
            const SizedBox(height: AppSpacing.md),
            RadioGroup<Brightness>(
              groupValue: choice,
              onChanged: (value) {
                if (value != null) update(() => choice = value);
              },
              child: Column(
                children: [
                  for (final mode in [Brightness.light, Brightness.dark]) ...[
                    if (mode == Brightness.dark) const Divider(),
                    RadioListTile<Brightness>(
                      value: mode,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.trailing,
                      secondary: Icon(
                        mode == Brightness.light
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                      title: Text(mode == Brightness.light ? 'Light' : 'Dark'),
                      subtitle: Text(
                        mode == Brightness.light
                            ? 'Porcelain & Royal Blue'
                            : 'Midnight Graphite',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Apply theme',
              onPressed: () => Navigator.pop(context, choice),
            ),
            const SizedBox(height: AppSpacing.xxs),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
    if (mounted && result != null && result != current) widget.toggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final s = theme.semantic;
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    Widget heading(String title) => Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.md,
      ),
      child: AppSectionHeader(title),
    );

    return Scaffold(
      appBar: appearanceAppBar(
        context,
        tooltip: 'Toggle theme',
        onPressed: widget.toggle,
      ),
      body: ScreenBody(
        children: [
          Text('Design system', style: text.displayLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            dark ? 'Midnight Graphite' : 'Porcelain & Royal Blue',
            style: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
          ),
          heading('Interface'),
          _Swatches(
            colors: {
              'Canvas': theme.scaffoldBackgroundColor,
              'Surface': c.surface,
              'Secondary': c.surfaceContainerLow,
              'Elevated': c.surfaceContainerHigh,
              'Text': c.onSurface,
              'Supporting': c.onSurfaceVariant,
              'Action': c.primary,
              'Soft accent': c.primaryContainer,
              'Border': c.outlineVariant,
            },
          ),
          heading('Brand palette'),
          const _Swatches(
            colors: {
              'Blue': AppColors.blue,
              'Deep blue': AppColors.deepBlue,
              'Sky': AppColors.sky,
              'Cyan': AppColors.cyan,
              'Navy': AppColors.navy,
              'Soft blue': AppColors.softBlue,
            },
          ),
          heading('Status colors'),
          for (final (status, label) in [
            (AppStatus.success, 'Success'),
            (AppStatus.error, 'Error'),
            (AppStatus.warning, 'Warning'),
            (AppStatus.info, 'Information'),
            (AppStatus.neutral, 'Neutral'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  AppStatusBadge(status: status, label: label),
                  Text(
                    _hex(status.tone(s).base),
                    style: text.labelSmall?.copyWith(color: c.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          heading('Typography'),
          for (final (label, style) in [
            ('Display', text.displayLarge),
            ('Heading 1', text.headlineLarge),
            ('Heading 2', text.headlineMedium),
            ('Heading 3', text.headlineSmall),
            ('Title', text.titleMedium),
            ('Body large', text.bodyLarge),
            ('Body medium', text.bodyMedium),
            ('Body small', text.bodySmall),
            ('Button', text.labelLarge),
            ('Caption', text.labelSmall),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: style)),
                  Text(
                    '${style!.fontSize!.toInt()} / ${style.fontWeight!.value}',
                    style: text.labelSmall?.copyWith(color: c.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          heading('Spacing'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final gap in [
                AppSpacing.xxs,
                AppSpacing.xs,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xxxl,
                AppSpacing.huge,
                AppSpacing.section,
              ])
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSpacing.md,
                      height: gap,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('${gap.toInt()}', style: text.labelSmall),
                  ],
                ),
            ],
          ),
          heading('Corner radii'),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final radius in [
                AppRadius.small,
                AppRadius.control,
                AppRadius.card,
                AppRadius.large,
                AppRadius.sheet,
              ])
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 56,
                    minHeight: 56,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    color: c.secondaryContainer,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      '${radius.toInt()}',
                      style: text.labelMedium?.copyWith(
                        color: c.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          heading('Buttons'),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(label: 'Dialog', onPressed: _dialog),
              AppButton(
                label: 'Sheet',
                variant: AppButtonVariant.secondary,
                onPressed: _sheet,
              ),
              AppButton(
                label: 'Snackbar',
                variant: AppButtonVariant.outlined,
                onPressed: () => showAppSnackBar(context, 'Snackbar preview'),
              ),
              AppButton(
                label: 'About',
                variant: AppButtonVariant.text,
                onPressed: _about,
              ),
              AppIconButton(
                tooltip: 'Switch appearance',
                icon: Icons.contrast_rounded,
                onPressed: widget.toggle,
              ),
              const AppIconButton(
                tooltip: 'Unavailable',
                icon: Icons.add,
                onPressed: null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(label: 'Disabled', onPressed: null),
              AppButton(label: 'Saving…', loading: true, onPressed: null),
            ],
          ),
          heading('Text fields'),
          const _PreviewFields(),
          heading('Selection'),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              AppSelectionChip(
                label: 'Coast',
                selected: coast,
                onSelected: (v) => setState(() => coast = v),
              ),
              AppSelectionChip(
                label: 'Hills',
                selected: hills,
                onSelected: (v) => setState(() => hills = v),
              ),
              const AppSelectionChip(
                label: 'City',
                selected: false,
                onSelected: null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                AppSettingsRow(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark mode',
                  selected: dark,
                  onTap: widget.toggle,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Switch'),
                  value: enabled,
                  onChanged: (v) => setState(() => enabled = v),
                ),
                const Divider(),
                CheckboxListTile(
                  title: const Text('Checkbox'),
                  value: checked,
                  onChanged: (v) => setState(() => checked = v!),
                ),
              ],
            ),
          ),
          heading('Content and feedback'),
          const AppCard(
            child: AppSectionHeader(
              'Content card',
              description: 'Use a card to group closely related information.',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const AppInlineMessage('These choices only affect the preview.'),
          const SizedBox(height: AppSpacing.md),
          const LinearProgressIndicator(value: .64, semanticsLabel: 'Progress'),
          heading('Application states'),
          const AppStateView.loading(),
          const Divider(),
          const AppStateView.empty(
            title: 'No results',
            message: 'Try a different search term.',
          ),
          const Divider(),
          AppStateView.error(
            title: 'Couldn’t load the preview',
            message: 'Please try again.',
            onRetry: () => showAppSnackBar(context, 'Retry selected'),
          ),
          const Divider(),
          const AppStateView.offline(
            message: 'Check your connection and try again.',
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: destination,
        animationDuration: AppMotion.duration(context, AppMotion.component),
        onDestinationSelected: (v) => setState(() => destination = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}

String _hex(Color color) =>
    '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

class _Swatches extends StatelessWidget {
  const _Swatches({required this.colors});
  final Map<String, Color> colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth ~/ MediaQuery.textScalerOf(context).scale(96);
        final width =
            (constraints.maxWidth + AppSpacing.sm) / columns.clamp(1, 3) -
            AppSpacing.sm;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.md,
          children: [
            for (final entry in colors.entries)
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: AppSpacing.huge,
                      decoration: BoxDecoration(
                        color: entry.value,
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(entry.key, style: theme.textTheme.labelMedium),
                    Text(
                      _hex(entry.value),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PreviewFields extends StatefulWidget {
  const _PreviewFields();

  @override
  State<_PreviewFields> createState() => _PreviewFieldsState();
}

class _PreviewFieldsState extends State<_PreviewFields> {
  final _label = TextEditingController(text: 'Weekend');

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Enter a value' : null;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ValueListenableBuilder(
        valueListenable: _label,
        builder: (context, value, _) => AppTextField(
          label: 'Label',
          controller: _label,
          prefixIcon: const Icon(Icons.label_outline),
          suffixIcon: _required(value.text) == null
              ? Icon(
                  Icons.check_circle_outline,
                  color: Theme.of(context).semantic.success.foreground,
                  semanticLabel: 'Valid',
                )
              : null,
          validator: _required,
          autovalidateMode: AutovalidateMode.always,
          textInputAction: TextInputAction.next,
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppTextField(
        label: 'Name',
        prefixIcon: const Icon(Icons.person_outline_rounded),
        validator: _required,
        autovalidateMode: AutovalidateMode.always,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: AppSpacing.md),
      const AppTextField(
        label: 'Password',
        kind: AppFieldKind.password,
        helperText: 'Use a sample value only.',
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: AppSpacing.md),
      const AppTextField(label: 'Search', kind: AppFieldKind.search),
    ],
  );
}
