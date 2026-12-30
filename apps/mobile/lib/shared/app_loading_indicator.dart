import 'package:material_ui/material_ui.dart';

import '../core/theme/trip_pulse_theme.dart';

/// Pass a null label when adjacent text already announces the operation.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.label = 'Loading',
    this.size = AppSize.iconLarge,
  });

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).progressIndicatorTheme.color;
    final indicator = SizedBox.square(
      dimension: size,
      child: AppMotion.reduced(context)
          ? Icon(Icons.hourglass_empty_rounded, size: size, color: color)
          : CircularProgressIndicator(strokeWidth: size / 8),
    );
    return Semantics(
      label: label,
      liveRegion: label != null,
      excludeSemantics: true,
      child: indicator,
    );
  }
}
