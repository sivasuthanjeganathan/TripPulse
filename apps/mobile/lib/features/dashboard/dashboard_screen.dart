import 'package:material_ui/material_ui.dart';

import '../../shared/screen_body.dart';
import 'hill_country.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.openAppearance});

  final VoidCallback openAppearance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'TripPulse',
          style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Appearance',
            onPressed: openAppearance,
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ScreenBody(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? const [Color(0xFF142D62), Color(0xFF1C4CAE)]
                    : const [Color(0xFF14367E), Color(0xFF2563EB)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  child: Text(
                    'A little further,\ntogether.',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  child: CustomPaint(
                    painter: HillCountry(dark: dark),
                    child: const SizedBox(height: 120),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Travel in Sri Lanka',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Trip planning, maps, group features, AI assistance and safety '
            'tools are unavailable in this build.',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
