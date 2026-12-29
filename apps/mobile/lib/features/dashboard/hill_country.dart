import 'package:flutter/rendering.dart';

/// Decorative landscape for the dashboard, independent of location or map data.
class HillCountry extends CustomPainter {
  const HillCountry({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final paint = Paint()
      ..color = dark ? const Color(0xFFE0F2FE) : const Color(0xFFFFDB91);
    canvas.drawCircle(Offset(width * .74, height * .38), 26, paint);

    canvas.save();
    canvas.scale(width / 360, height / 120);
    void ridge(Path path, Color color) {
      path
        ..lineTo(360, 120)
        ..lineTo(0, 120)
        ..close();
      canvas.drawPath(path, paint..color = color);
    }

    ridge(
      Path()
        ..moveTo(0, 72)
        ..quadraticBezierTo(45, 19, 108, 52)
        ..cubicTo(204, 100, 195, 17, 259, 48)
        ..quadraticBezierTo(325, 76, 360, 32),
      dark ? const Color(0xFF3563AD) : const Color(0xFF69C4ED),
    );
    ridge(
      Path()
        ..moveTo(0, 49)
        ..cubicTo(57, 40, 93, 108, 182, 81)
        ..quadraticBezierTo(298, 41, 360, 73),
      dark ? const Color(0xFF203F7B) : const Color(0xFF237EBD),
    );
    ridge(
      Path()
        ..moveTo(0, 93)
        ..cubicTo(87, 64, 150, 121, 238, 93)
        ..quadraticBezierTo(291, 79, 360, 49),
      dark ? const Color(0xFF10264D) : const Color(0xFF14367E),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(HillCountry oldDelegate) => oldDelegate.dark != dark;
}
