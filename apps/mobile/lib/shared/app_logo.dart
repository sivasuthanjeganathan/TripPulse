import 'package:material_ui/material_ui.dart';

import '../core/assets/branding_assets.dart';
import '../core/theme/app_tokens.dart';

/// Original transparent artwork. The host provides a suitable light surface.
/// Set [semanticLabel] to null when nearby text already identifies the brand.
class AppLogo extends StatelessWidget {
  const AppLogo.wordmark({
    super.key,
    this.height = AppSize.iconLarge,
    this.semanticLabel = 'TripPulse',
  }) : _asset = BrandingAssets.transparentWordmark,
       _aspectRatio = 1429 / 326;

  const AppLogo.mark({
    super.key,
    this.height = AppSize.iconLarge,
    this.semanticLabel = 'TripPulse',
  }) : _asset = BrandingAssets.mark,
       _aspectRatio = 234 / 263;

  final String _asset;
  final double _aspectRatio;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Image(
    image: AssetImage(_asset),
    width: height * _aspectRatio,
    height: height,
    fit: BoxFit.contain,
    semanticLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
  );
}
