// Run with flutter run -t test/support/design_system_showcase.dart.
// This entry point is isolated from the production router and application.
import 'package:material_ui/material_ui.dart';
import 'package:trippulse/core/theme/trip_pulse_theme.dart';
import 'package:trippulse/shared/screen_body.dart';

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
    final reset = await showDialog<bool>(
      context: context,
      animationStyle: AppMotion.reduced(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Reset filters?'),
        content: const Text(
          'This will clear your landscape selections in the preview.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (mounted && reset == true) {
      setState(() {
        coast = false;
        hills = false;
      });
    }
  }

  Future<void> _sheet() async {
    final current = Theme.of(context).brightness;
    var choice = current;
    final result = await showModalBottomSheet<Brightness>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      sheetAnimationStyle: AppMotion.reduced(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final theme = Theme.of(context);
          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Preview theme',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'This choice only affects the design preview.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    RadioGroup<Brightness>(
                      groupValue: choice,
                      onChanged: (value) {
                        if (value != null) update(() => choice = value);
                      },
                      child: Column(
                        children: [
                          for (final mode in [
                            Brightness.light,
                            Brightness.dark,
                          ]) ...[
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
                              title: Text(
                                mode == Brightness.light ? 'Light' : 'Dark',
                              ),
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
                    FilledButton(
                      onPressed: () => Navigator.pop(context, choice),
                      child: const Text('Apply theme'),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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
      child: Semantics(
        header: true,
        child: Text(title, style: text.titleLarge),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppSize.touch,
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.toggle,
            icon: Icon(
              dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            ),
          ),
        ],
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
          for (final (label, icon, tone) in [
            ('Success', Icons.check_circle_outline, s.success),
            ('Error', Icons.error_outline, s.error),
            ('Warning', Icons.warning_amber_rounded, s.warning),
            ('Information', Icons.info_outline, s.info),
            ('Neutral', Icons.remove_circle_outline, s.neutral),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: tone.container,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(icon, color: tone.onContainer),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          label,
                          style: text.titleMedium?.copyWith(
                            color: tone.onContainer,
                          ),
                        ),
                      ),
                      Text(
                        _hex(tone.base),
                        style: text.labelSmall?.copyWith(
                          color: tone.onContainer,
                        ),
                      ),
                    ],
                  ),
                ),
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
              FilledButton(onPressed: _dialog, child: const Text('Dialog')),
              ElevatedButton(onPressed: _sheet, child: const Text('Sheet')),
              OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Snackbar preview')),
                ),
                child: const Text('Snackbar'),
              ),
              TextButton(
                onPressed: widget.toggle,
                child: const Text('Toggle theme'),
              ),
              const FilledButton(onPressed: null, child: Text('Disabled')),
            ],
          ),
          heading('Text fields'),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Destination',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
              errorText: 'Enter a name',
            ),
          ),
          heading('Selection'),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              FilterChip(
                label: const Text('Coast'),
                selected: coast,
                onSelected: (v) => setState(() => coast = v),
              ),
              FilterChip(
                label: const Text('Hills'),
                selected: hills,
                onSelected: (v) => setState(() => hills = v),
              ),
              const FilterChip(
                label: Text('City'),
                selected: false,
                onSelected: null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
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
          heading('Progress'),
          const LinearProgressIndicator(value: .64),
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
