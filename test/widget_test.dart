import 'package:butterfly_go/main.dart';
import 'package:butterfly_go/screens/home.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final icons = FontLoader("MaterialIcons")
      ..addFont(rootBundle.load("fonts/MaterialIcons-Regular.otf"));
    await icons.load();
    for (final family in ["Nunito", "Fraunces"]) {
      final loader = FontLoader(family)
        ..addFont(
          rootBundle.load("assets/fonts/${family.replaceAll(" ", "")}.ttf"),
        );
      await loader.load();
    }
  });
  test('Saudação respeita o horário e o nome escolhido', () {
    for (final entry in {
      4: 'Boa noite',
      5: 'Bom dia',
      11: 'Bom dia',
      12: 'Boa tarde',
      17: 'Boa tarde',
      18: 'Boa noite',
    }.entries) {
      expect(greeting(entry.key, 'Bia'), '${entry.value}, Bia!');
    }
  });
  for (final size in [const Size(402, 874), const Size(320, 568)]) {
    testWidgets('Fluxo completo em $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ButterflyGoApp());
      expect(find.text('Google'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Salmos 23:1'), findsOneWidget);
      final invite = find.text('bichinho');
      expect(invite, findsOneWidget);
      final bubble = find.textContaining('É assim que chamamos');
      await tester.tap(invite);
      await tester.pumpAndSettle();
      expect(bubble, findsOneWidget);
      await tester.tap(bubble);
      await tester.pumpAndSettle();
      expect(bubble, findsOneWidget);
      await tester.tap(invite);
      await tester.pumpAndSettle();
      expect(bubble, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(bubble, findsOneWidget);
      await tester.tap(find.textContaining('Salmos 23:1'));
      await tester.pumpAndSettle();
      expect(bubble, findsNothing);
      await tester.tap(invite);
      await tester.pumpAndSettle();
      await tester.drag(find.text("COLEÇÃO"), const Offset(0, 120));
      await tester.pumpAndSettle();
      expect(invite, findsNothing);
      await tester.tap(find.bySemanticsLabel('Câmera'));
      await tester.pumpAndSettle();
      expect(find.byType(CameraScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      expect(invite, findsNothing);
      await tester.drag(find.text('COLEÇÃO'), const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(invite, findsOneWidget);
    });
  }
}
