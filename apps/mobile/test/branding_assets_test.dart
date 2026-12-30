import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/core/assets/branding_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the bundled branding PNGs decode at their native sizes', () async {
    const sizes = {
      BrandingAssets.wordmark: (1429, 326),
      BrandingAssets.transparentWordmark: (1429, 326),
      BrandingAssets.mark: (234, 263),
      BrandingAssets.wordmarkRemainder: (1258, 326),
    };

    for (final entry in sizes.entries) {
      final data = await rootBundle.load(entry.key);
      final codec = await ui.instantiateImageCodec(Uint8List.sublistView(data));
      addTearDown(codec.dispose);
      final image = (await codec.getNextFrame()).image;
      addTearDown(image.dispose);
      expect((image.width, image.height), entry.value, reason: entry.key);
    }
  });
}
