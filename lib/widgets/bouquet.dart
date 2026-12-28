import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Bouquet extends StatelessWidget {
  const Bouquet({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _Flowers());
}

class _Flowers extends CustomPainter {
  const _Flowers();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    final stem = Paint()
      ..color = forest
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(7, 16)
        ..quadraticBezierTo(17, 20, 23, 37)
        ..moveTo(33, 16)
        ..quadraticBezierTo(23, 22, 17, 37)
        ..moveTo(20, 8)
        ..lineTo(20, 36),
      stem,
    );
    for (final side in [-1, 1]) {
      canvas.save();
      canvas.translate(20, 31);
      canvas.scale(side.toDouble(), 1);
      canvas.drawPath(
        Path()
          ..cubicTo(7, 0, 12, -1, 16, -9)
          ..quadraticBezierTo(6, -9, 0, 0),
        Paint()..color = forest,
      );
      canvas.restore();
    }
    void blossom(double x, double y, double scale, Color color) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(const Offset(0, -4.7), 3.9, Paint()..color = color);
        canvas.rotate(math.pi * 2 / 5);
      }
      canvas.drawCircle(
        Offset.zero,
        2.6,
        Paint()..color = const Color(0xffffd689),
      );
      canvas.restore();
    }

    blossom(20, 9, 1, const Color(0xffb95772));
    blossom(7.5, 16, .86, const Color(0xffdd8894));
    blossom(32.5, 16, .86, const Color(0xffcf7586));
  }

  @override
  bool shouldRepaint(_Flowers oldDelegate) => false;
}
