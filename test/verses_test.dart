import 'package:butterfly_go/services/verses.dart';
import 'package:butterfly_go/widgets/verse_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  const sample = {
    'id': 'GEN.1.1',
    'text': '  Texto de teste.\nLinha dois.  ',
    'reference': 'Gênesis 1:1',
    'copyright': 'Aviso de teste',
    'translation': 'NVI',
    'bibleId': 129,
  };
  test('Preserva caracteres e persiste somente o identificador', () async {
    final provider = NviProvider((last) async => sample);
    final value = await provider.next();
    expect(value?.text, sample['text']);
    expect(
      value?.link.toString(),
      'https://www.bible.com/pt/bible/129/GEN.1.1.NVI',
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'verse.last'});
    expect(prefs.getString('verse.last'), 'GEN.1.1');
    expect(await provider.next(), isNull);
  });
  test('Rejeita outra edição, falta de crédito e falha de rede', () async {
    for (final change in [
      {'bibleId': 1},
      {'translation': 'Outra'},
      {'copyright': ''},
    ]) {
      expect(
        await NviProvider((_) async => {...sample, ...change}).next(),
        isNull,
      );
    }
    expect(await NviProvider((_) async => throw Exception()).next(), isNull);
  });
  testWidgets('Exibe o texto integral, links e aviso fornecido', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 354,
              height: 310,
              child: VerseCard(provider: NviProvider((_) async => sample)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(sample['text'] as String), findsOneWidget);
    expect(find.text('Gênesis 1:1 · NVI'), findsOneWidget);
    expect(find.text('© Biblica'), findsOneWidget);
    expect(find.text('YouVersion ↗'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Aviso de teste'), findsNothing);
    await tester.ensureVisible(find.text('© Biblica'));
    await tester.tap(find.text('© Biblica'));
    await tester.pumpAndSettle();
    expect(find.text('Aviso de teste'), findsOneWidget);
  });

  testWidgets(
    'Créditos longos permanecem acessíveis em tela pequena e saem ao pausar',
    (tester) async {
      final notice = ('Crédito de teste. ' * 18).trim();
      final provider = NviProvider(
        (_) async => {
          ...sample,
          'copyright': '$notice\n$notice',
          'text': 'Texto fictício. ' * 10,
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 310,
              height: 260,
              child: VerseCard(provider: provider),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final credit = tester.getCenter(find.text('© Biblica'));
      expect(
        credit.dy,
        greaterThan(tester.getBottomLeft(find.byType(VerseCard)).dy - 30),
      );
      await tester.dragFrom(
        tester.getCenter(find.byType(VerseCard)),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('© Biblica')), credit);
      expect(find.text(notice), findsNothing);
      await tester.ensureVisible(find.text('© Biblica'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('© Biblica'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(notice));
      await tester.pumpAndSettle();
      expect(find.text(notice).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      // O Flutter só volta a desenhar quadros ao sair da pausa.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text(notice), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    },
  );
}
