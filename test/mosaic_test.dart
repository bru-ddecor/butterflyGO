import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:butterfly_go/widgets/mosaic.dart';
import 'package:butterfly_go/screens/flower_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Fileiras sem lacunas, com altura limitada e última fileira parcial',
    () {
      final ratios = [.5, 1.0, 3.2, .75, .75, .38];
      final rows = arrange(ratios, 360);
      expect(rows.length, 4);
      var next = 0;
      for (final row in rows) {
        expect(row.start, next);
        expect(row.height, lessThanOrEqualTo(240));
        final used = ratios
            .sublist(row.start, row.end)
            .fold<double>(0, (s, r) => s + r * row.height);
        expect(used, row == rows.last ? lessThan(360) : closeTo(360, .001));
        next = row.end;
      }
      expect(next, ratios.length);
    },
  );
  test('Recorte livre usa pixels do original e preserva o arquivo', () async {
    final file = File('assets/images/floresta-splash.png');
    final before = await file.readAsBytes();
    final crop = await cropPhoto(
      file,
      const ui.Rect.fromLTRB(.25, 0, .75, .25),
    );
    final codec = await ui.instantiateImageCodec(crop);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 402);
    expect(frame.image.height, 437);
    frame.image.dispose();
    codec.dispose();
    expect(await file.readAsBytes(), before);
  });
}
