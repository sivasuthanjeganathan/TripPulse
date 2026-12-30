import 'package:flutter/rendering.dart';

/// A decorative view of Ella's Nine Arch Bridge. All coordinates share
/// one illustration viewport so the artwork can scale with the card.
class HillCountry extends CustomPainter {
  const HillCountry({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 232);
    final paint = Paint();
    void ridge(Path path, Color color) {
      path
        ..lineTo(360, 232)
        ..lineTo(0, 232)
        ..close();
      canvas.drawPath(path, paint..color = color);
    }

    const sky = Rect.fromLTWH(0, 0, 360, 148);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0x00183475), Color(0xFF3153A1), Color(0xFF986CA8)]
              : const [Color(0x0048BDF8), Color(0xFF73CEFA), Color(0xFFFFDFB4)],
        ).createShader(sky),
    );

    const sun = Offset(266, 56);
    final glow = dark ? const Color(0xFFE0F2FE) : const Color(0xFFFFE5A6);
    for (final radius in [56.0, 40.0, 26.0]) {
      canvas.drawCircle(
        sun,
        radius,
        paint..color = glow.withValues(alpha: radius == 26 ? 1 : .13),
      );
    }
    if (dark) {
      for (final point in const [
        Offset(32, 6),
        Offset(94, 32),
        Offset(182, 14),
        Offset(129, 58),
        Offset(221, 44),
        Offset(334, 23),
        Offset(302, 8),
      ]) {
        canvas.drawCircle(point, 1, paint);
      }
    } else {
      for (final bird in const [
        Offset(126, 43),
        Offset(150, 36),
        Offset(166, 47),
      ]) {
        canvas.drawPath(
          Path()
            ..moveTo(bird.dx - 6, bird.dy - 2)
            ..relativeQuadraticBezierTo(4, 0, 6, 3)
            ..relativeQuadraticBezierTo(2, -4, 6, -4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFF215795),
        );
      }
    }
    ridge(
      Path()
        ..moveTo(0, 88)
        ..lineTo(72, 61)
        ..lineTo(93, 67)
        ..lineTo(111, 64)
        ..lineTo(184, 95)
        ..lineTo(249, 76)
        ..lineTo(268, 79)
        ..lineTo(329, 56)
        ..lineTo(360, 64),
      dark ? const Color(0xFF425CA1) : const Color(0xFF66A9D4),
    );
    ridge(
      Path()
        ..moveTo(0, 108)
        ..quadraticBezierTo(72, 70, 150, 120)
        ..cubicTo(246, 67, 266, 112, 360, 63),
      dark ? const Color(0xFF274585) : const Color(0xFF378CAD),
    );
    ridge(
      Path()
        ..moveTo(0, 73)
        ..cubicTo(97, 82, 88, 115, 206, 146)
        ..quadraticBezierTo(323, 130, 360, 95),
      dark ? const Color(0xFF1E396B) : const Color(0xFF217F88),
    );
    _bridge(canvas);

    ridge(
      Path()
        ..moveTo(0, 212)
        ..cubicTo(190, 197, 227, 160, 360, 98),
      dark ? const Color(0xFF18485E) : const Color(0xFF299582),
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(100, 211 + i * 10)
          ..quadraticBezierTo(192, 179 + i * 14, 360, 120 + i * 13),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = dark ? const Color(0xFF20566A) : const Color(0xFF4DB398),
      );
    }
    ridge(
      Path()
        ..moveTo(0, 106)
        ..cubicTo(88, 110, 80, 177, 272, 232)
        ..lineTo(360, 232),
      dark ? const Color(0xFF112E52) : const Color(0xFF14667C),
    );
    final foreground = dark ? const Color(0xFF091D39) : const Color(0xFF0B435F);
    ridge(
      Path()
        ..moveTo(0, 160)
        ..quadraticBezierTo(94, 207, 194, 219)
        ..quadraticBezierTo(266, 215, 360, 162),
      foreground,
    );
    _palm(canvas, const Offset(35, 84), 1, foreground);
    _palm(canvas, const Offset(69, 132), .62, foreground);
    _palm(canvas, const Offset(342, 135), .82, foreground);
    canvas.restore();
  }

  void _bridge(Canvas canvas) {
    canvas.save();
    canvas.translate(54, 132);
    canvas.skew(0, -.07);
    final paint = Paint();
    final stone = dark ? const Color(0xFF7288B2) : const Color(0xFFE9B782);
    final shade = dark ? const Color(0xFF28395D) : const Color(0xFF925D4A);
    final arches = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(const Rect.fromLTWH(0, 0, 252, 100));
    for (var x = 14.0; x < 252; x += 28) {
      arches
        ..moveTo(x - 11, 100)
        ..lineTo(x - 11, 23)
        ..cubicTo(x - 11, 5, x + 11, 5, x + 11, 23)
        ..lineTo(x + 11, 100)
        ..close();
    }
    canvas.drawPath(arches.shift(const Offset(4, 1)), paint..color = shade);
    canvas.drawPath(arches, paint..color = stone);
    canvas.drawRect(const Rect.fromLTWH(0, 2, 252, 2), paint..color = shade);
    canvas.drawRect(const Rect.fromLTWH(0, -2, 252, 3), paint..color = stone);
    // Carriages and warm windows give the structure a sense of scale.
    for (var i = 0; i < 4; i++) {
      final x = 52.0 + 31 * i;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, -14, 30, 12),
          const Radius.circular(2),
        ),
        paint..color = const Color(0xFFAD4039),
      );
      canvas.drawRect(
        Rect.fromLTWH(x, -15, 30, 2),
        paint..color = const Color(0xFF28395D),
      );
      for (var j = 0; j < 5; j++) {
        canvas.drawRect(
          Rect.fromLTWH(x + 3 + j * 5, -11, 3, 4),
          paint
            ..color = dark ? const Color(0xFFFFD482) : const Color(0xFFFFEACE),
        );
      }
    }
    canvas.restore();
  }

  void _palm(Canvas canvas, Offset crown, double scale, Color color) {
    canvas.save();
    canvas.translate(crown.dx, crown.dy);
    canvas.scale(scale);
    final paint = Paint()..color = color;
    canvas.drawPath(
      Path()
        ..moveTo(-1, 0)
        ..quadraticBezierTo(-1, 54, -22, 115)
        ..lineTo(-13, 115)
        ..quadraticBezierTo(4, 45, 2, 0)
        ..close(),
      paint,
    );
    for (final angle in [-.75, -.2, .37, .96, 2.22, 2.79, 3.45, 4.04]) {
      canvas.save();
      canvas.rotate(angle);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(19, -15, 40, 3)
          ..quadraticBezierTo(26, -2, 20, 1)
          ..lineTo(15, -2)
          ..lineTo(16, 1)
          ..quadraticBezierTo(6, -2, 0, 0),
        paint,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HillCountry oldDelegate) => oldDelegate.dark != dark;
}
