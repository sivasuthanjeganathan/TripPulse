import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// All destinations are in Flutter logical pixels relative to the full view.
class BrandingFrame {
  const BrandingFrame._(
    this.mark,
    this.remainder,
    this.reveal,
    this.inkOpacity,
    this.opacity,
  );

  static const duration = Duration(milliseconds: 950);
  static const sourceSize = Size(1429, 326);
  static const markSize = Size(234, 263);

  final Rect mark;
  final Rect remainder;
  final double reveal;
  final double inkOpacity;
  final double opacity;

  static Rect centeredMark(Offset center, double width) => Rect.fromCenter(
    center: center,
    width: width,
    height: width * markSize.height / markSize.width,
  );

  factory BrandingFrame.at({
    required Size size,
    required EdgeInsets padding,
    required double progress,
    Rect? nativeMark,
  }) {
    final ms = progress * duration.inMilliseconds;
    double phase(int from, int to, Curve curve) =>
        curve.transform(((ms - from) / (to - from)).clamp(0.0, 1.0));

    final safe = padding.deflateRect(Offset.zero & size);
    final width = math.min(
      360.0,
      math.min(safe.width * .74, safe.height * 1.55),
    );
    final s = math.max(0.0, width) / sourceSize.width;
    final origin =
        safe.center - Offset(sourceSize.width, sourceSize.height) * (s / 2);
    final target = (origin + Offset(0, 9 * s)) & (markSize * s);
    // The native mark is centered in the window, not the SafeArea.
    final start = nativeMark ?? centeredMark(size.center(Offset.zero), 96);
    final travel = phase(0, 250, Curves.easeInOutCubic);
    final mark = Rect.lerp(start, target, travel)!;
    final drift = 18 * (1 - phase(150, 650, Curves.easeOutCubic));
    // The r tucks under the crossbar. Its origin is 171, not 234.
    final remainder = Rect.fromLTWH(
      mark.left + (171 - drift) * s,
      origin.dy,
      1258 * s,
      sourceSize.height * s,
    );
    return BrandingFrame._(
      mark,
      remainder,
      phase(150, 650, Curves.easeInOut),
      // Clear the lettering before the dashboard text becomes prominent.
      1 - phase(750, 890, Curves.easeOut),
      1 - phase(750, 950, Curves.easeInOut),
    );
  }
}
