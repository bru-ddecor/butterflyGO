import 'dart:io';
import 'dart:ui';
import 'package:butterfly_go/widgets/album_flower.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Renderiza a camada transparente a partir da mesma flor usada no álbum.
void main() {
  testWidgets('Desenha a flor, a borboleta e as iniciais do ícone', (
    tester,
  ) async {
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
    // Recorte da borboleta no PNG original do Figma, sem as letras da marca.
    await tester.runAsync(() async {
      final codec = await instantiateImageCodec(
        File('assets/images/logo-butterfly-go.png').readAsBytesSync(),
      );
      final logo = (await codec.getNextFrame()).image;
      expect(logo.width, 633);
      expect(logo.height, 342);
      canvas.drawImageRect(
        logo,
        const Rect.fromLTWH(340, 39, 94, 87),
        const Rect.fromLTWH(60, 10, 94 * .31, 87 * .31),
        Paint()..filterQuality = FilterQuality.high,
      );
      // O B e o GO! vêm do mesmo arquivo para preservar a escrita original.
      final signature = Paint()
        ..filterQuality = FilterQuality.high
        ..color = const Color(0x92ffffff);
      canvas.drawImageRect(
        logo,
        const Rect.fromLTWH(1, 61, 165, 180),
        const Rect.fromLTWH(57, 75, 13.2, 14.4),
        signature,
      );
      canvas.drawImageRect(
        logo,
        const Rect.fromLTWH(201, 214, 231, 111),
        const Rect.fromLTWH(70.4, 78.8, 14.784, 7.104),
        signature,
      );
      logo.dispose();
      codec.dispose();
    });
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
