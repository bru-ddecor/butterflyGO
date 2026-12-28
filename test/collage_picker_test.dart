import 'dart:typed_data';
import 'package:butterfly_go/widgets/collage_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Galeria do celular permite cancelar ou usar uma foto sem cards extras',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Editor'))),
      );
      final context = tester.element(find.text('Editor'));
      final sample = Uint8List.fromList([1, 2, 3]);
      for (final bytes in [null, sample]) {
        double? requestedSide;
        final choice = pickCollagePhoto(
          context,
          [],
          [],
          galleryPicker: ({side}) async {
            requestedSide = side;
            return bytes;
          },
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Galeria do celular'));
        await tester.pumpAndSettle();
        expect(await choice, bytes == null ? null : MemoryImage(bytes));
        expect(requestedSide, 1440);
        expect(find.text('Escolher foto'), findsNothing);
      }
    },
  );
}
