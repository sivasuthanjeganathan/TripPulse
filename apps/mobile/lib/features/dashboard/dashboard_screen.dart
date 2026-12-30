import 'package:material_ui/material_ui.dart';

import '../../core/theme/trip_pulse_theme.dart';
import '../../shared/screen_body.dart';
import 'hill_country.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.openAppearance});

  final VoidCallback openAppearance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppSize.touch,
        actions: [
          IconButton(
            tooltip: 'Appearance',
            onPressed: openAppearance,
            icon: Icon(
              dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            ),
          ),
        ],
      ),
      body: ScreenBody(
        children: [
          Semantics(
            header: true,
            child: Text(
              'A little further,\ntogether.',
              style: text.displayLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            elevation: AppElevation.flat,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: dark ? AppColors.heroDark : AppColors.heroLight,
              ),
              child: AspectRatio(
                aspectRatio: 360 / 232,
                child: CustomPaint(painter: HillCountry(dark: dark)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.place_outlined,
                size: AppSize.iconSmall,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  'Nine Arch Bridge, Ella',
                  style: text.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Semantics(
            header: true,
            child: Text('Travel in Sri Lanka', style: text.headlineMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: Text(
              'Trip planning, maps, group features, AI assistance and safety '
              'tools are unavailable in this build.',
              style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
