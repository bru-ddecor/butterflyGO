import 'dart:io';
import 'dart:ui';
import 'package:butterfly_go/widgets/album_flower.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Renderiza a camada transparente a partir da mesma flor usada no álbum.
void main() {
  testWidgets('Desenha a flor e a borboleta do ícone', (tester) async {
    await tester.pumpWidget(const AlbumFlower());
    final flower = tester
        .widget<CustomPaint>(find.byType(CustomPaint))
        .painter!;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..scale(20);
    canvas.save();
    canvas.translate(7, 20);
    flower.paint(canvas, const Size.square(76));
    canvas.restore();
    canvas.translate(74, 23);
    canvas.rotate(.38);
    canvas.scale(.82);
    final ink = Paint()..color = const Color(0xff19305c);
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(side, 1);
      canvas.drawPath(
        Path()
          ..moveTo(1, 1)
          ..cubicTo(2, -5, 12, -14, 15, -12)
          ..cubicTo(17, -10, 15, 0, 8, 1)
          ..cubicTo(16, 5, 8, 14, 4, 10)
          ..quadraticBezierTo(1, 7, 1, 1),
        ink,
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, -3)
          ..quadraticBezierTo(1, -7, 4, -9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1
          ..color = ink.color,
      );
      canvas.restore();
    }
    canvas.drawOval(const Rect.fromLTWH(-1.1, -4, 2.2, 13), ink);
    final picture = recorder.endRecording();
    await tester.runAsync(() async {
      final image = await picture.toImage(2000, 2000);
      final png = await image.toByteData(format: ImageByteFormat.png);
      File('build/launcher.png').writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
    });
    picture.dispose();
  });
}
