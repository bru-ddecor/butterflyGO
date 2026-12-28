import 'package:butterfly_go/widgets/square_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final ratio in [.5, 2.0]) {
    testWidgets(
      'Foto $ratio ocupa o quadrado e permite arraste sem borda vazia',
      (tester) async {
        const key = Key('foto');
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 400,
                child: ListView(
                  children: [
                    SizedBox.square(
                      dimension: 300,
                      child: PhotoViewport(
                        side: 300,
                        ratio: ratio,
                        photo: const ColoredBox(key: key, color: Colors.green),
                      ),
                    ),
                    const SizedBox(height: 400),
                  ],
                ),
              ),
            ),
          ),
        );
        final frame = tester.getRect(find.byType(InteractiveViewer));
        final photo = find.byKey(key);
        expect(tester.getRect(photo).center, frame.center);
        expect(tester.getRect(photo).shortestSide, 300);
        final delta = ratio < 1 ? const Offset(0, -120) : const Offset(-120, 0);
        await tester.timedDragFrom(
          frame.center,
          delta,
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(InteractiveViewer)), frame);
        expect(tester.getRect(photo).center, isNot(frame.center));
        await tester.dragFrom(frame.center, delta * 4);
        await tester.pumpAndSettle();
        expect(tester.getRect(photo).inflate(.001).intersect(frame), frame);
      },
    );
  }
}
