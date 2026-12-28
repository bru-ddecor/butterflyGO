import 'dart:math' as math;
import 'package:flutter/material.dart';

class AlbumFlower extends StatelessWidget {
  const AlbumFlower({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _YellowFlower());
}

class _YellowFlower extends CustomPainter {
  const _YellowFlower();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final paint = Paint()..color = const Color(0xff45612e);
    canvas.drawPath(
      Path()
        ..moveTo(44, 46)
        ..quadraticBezierTo(65, 68, 57, 96)
        ..quadraticBezierTo(54, 99, 52, 95)
        ..quadraticBezierTo(58, 69, 39, 48),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(55, 86)
        ..quadraticBezierTo(51, 64, 25, 64)
        ..quadraticBezierTo(33, 84, 55, 86),
      paint..color = const Color(0xff719343),
    );
    canvas.drawPath(
      Path()
        ..moveTo(56, 79)
        ..quadraticBezierTo(59, 59, 81, 53)
        ..quadraticBezierTo(76, 73, 56, 79),
      paint..color = const Color(0xff537532),
    );

    canvas.translate(46, 49);
    canvas.rotate(-.32);
    // As pétalas externas se abrem mais que as do centro.
    void layer(int count, double width, double height, int base, int tip) {
      paint.shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(base), Color(tip)],
      ).createShader(Rect.fromLTWH(-width, -height, width * 2, height));
      for (int i = 0; i < count; i++) {
        final t = 2 * i / (count - 1) - 1;
        final x = width * t;
        final y = -height * (1 - .61 * t * t) + 2 * math.sin(i * 4);
        final angle = math.atan2(x - t * 10, -y);
        final dx = 3.6 * math.cos(angle);
        final dy = 3.6 * math.sin(angle);
        canvas.drawPath(
          Path()
            ..moveTo(t * 10 - 2, 0)
            ..quadraticBezierTo(x * .68 - dx, y * .68 - dy, x - dx, y - dy)
            ..quadraticBezierTo(x + dy * .15, y - dx, x + dx, y + dy)
            ..quadraticBezierTo(x * .68 + dx, y * .68 + dy, t * 10 + 2, 0),
          paint,
        );
      }
    }

    layer(16, 41, 42, 0xffcc7500, 0xffffc400);
    layer(13, 38, 36, 0xffea9400, 0xffffe634);
    layer(12, 35, 28, 0xffde7d00, 0xffffbf00);
    layer(9, 30, 19, 0xffff9e00, 0xffffeb44);
    paint.shader = null;
    canvas.drawPath(
      Path()
        ..moveTo(-23, -7)
        ..quadraticBezierTo(-8, -4, 0, 1)
        ..lineTo(9, -6)
        ..lineTo(8, -2)
        ..lineTo(24, -7)
        ..quadraticBezierTo(0, 21, -23, -7),
      paint..color = const Color(0xff638238),
    );
  }

  @override
  bool shouldRepaint(_YellowFlower oldDelegate) => false;
}
