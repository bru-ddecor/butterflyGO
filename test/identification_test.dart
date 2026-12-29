import 'dart:async';
import 'dart:io';
import 'package:butterfly_go/screens/card_detail.dart';
import 'package:butterfly_go/services/collection.dart';
import 'package:butterfly_go/services/identification.dart';
import 'package:butterfly_go/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const example = {
  'title': 'Borboleta do jardim',
  'commonName': 'Borboleta',
  'confidence': 'média',
  'category': 'butterfly',
  'scientificName': null,
  'description':
      'As asas escuras têm manchas claras e pequenos detalhes vermelhos.',
  'curiosities': ['Borboletas sentem sabores com os pés.'],
};

class Album extends ChangeNotifier implements Collection {
  Album(File file)
    : items = [
        Sighting({
          'id': 'teste',
          'photo_path': 'local.jpg',
          'category': 'butterfly',
          'title': 'não identificado',
          'description': '',
          'notes': 'Na trilha',
        }, file),
      ];
  @override
  final List<Sighting> items;
  int writes = 0;
  @override
  Future<void> edit(String id, String title, String description) async {
    writes++;
    items.single.row.addAll({'title': title, 'description': description});
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeVision implements IdentificationService {
  int used = 2, checks = 0, calls = 0;
  bool temporary = false;
  late final result = Completer<Suggestion>();
  @override
  Future<Quota> quota(Sighting card) async {
    checks++;
    return Quota(
      used,
      5,
      DateTime.now().add(const Duration(days: 1)),
      temporary: temporary,
    );
  }

  @override
  Future<Suggestion> identify(Sighting card) {
    calls++;
    return result.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final name in ['MaterialIcons', 'DMSans', 'Fraunces']) {
      final font = FontLoader(name)
        ..addFont(
          rootBundle.load(
            name == 'MaterialIcons'
                ? 'fonts/MaterialIcons-Regular.otf'
                : 'assets/fonts/$name.ttf',
          ),
        );
      await font.load();
    }
  });
  late Album album;
  late FakeVision service;
  setUp(() {
    album = Album(File('assets/images/floresta-splash.png'));
    service = FakeVision();
  });
  Future<void> openCard(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(402, 874);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: CardDetail(album, 'teste', service: service),
      ),
    );
    await t.pumpAndSettle();
    expect(service.checks, 0);
    expect(service.calls, 0);
  }

  final identify = find.text('Identificar com IA');
  Future<void> openQuota(WidgetTester t) async {
    await openCard(t);
    await t.tap(identify);
    await t.pumpAndSettle();
    expect(service.calls, 0);
  }

  Future<void> start(WidgetTester t) async {
    await openQuota(t);
    expect(find.text('3 de 5 disponíveis'), findsOneWidget);
    await t.tap(identify.last);
    await t.tap(identify.last);
    await t.pump();
    expect(service.calls, 1);
    expect(find.text('Identificando…'), findsOneWidget);
  }

  testWidgets('Exige toque, cota, confirmação e revisão antes de gravar', (
    t,
  ) async {
    await start(t);
    service.result.complete(Suggestion.parse(example));
    await t.pumpAndSettle();
    expect(album.writes, 0);
    await t.tap(find.text('Aplicar ao card'));
    await t.pumpAndSettle();
    expect(album.writes, 1);
    expect(album.items.single.notes, 'Na trilha');
    expect(find.text('Borboleta do jardim'), findsOneWidget);
    expect(find.textContaining('sentem sabores'), findsOneWidget);
    await t.tap(find.byTooltip('Editar card'));
    await t.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
  testWidgets('Cota cheia bloqueia o envio e mostra a renovação', (t) async {
    service.used = 5;
    await openQuota(t);
    expect(find.text('0 de 5 disponíveis'), findsOneWidget);
    expect(find.textContaining('Renova em'), findsOneWidget);
    expect(
      t
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      1,
    );
    await t.tap(identify.last);
    expect(service.calls, 0);
    expect(album.writes, 0);
    await t.tap(find.text('Voltar'));
    await t.pumpAndSettle();
  });
  testWidgets('Cancelar ignora a resposta tardia', (t) async {
    await start(t);
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    service.result.complete(Suggestion.parse(example));
    await t.pumpAndSettle();
    expect(album.writes, 0);
    expect(find.text('Aplicar ao card'), findsNothing);
  });
  testWidgets('Indisponibilidade temporária preserva o card', (t) async {
    await start(t);
    service.temporary = true;
    service.result.completeError(
      const IdentificationError('Tente mais tarde.'),
    );
    await t.pumpAndSettle();
    expect(find.text('Tente mais tarde.'), findsOneWidget);
    expect(album.writes, 0);
    await t.tap(find.text('Voltar'));
    await t.pumpAndSettle();
  });
  testWidgets('Incerteza mantém título vazio e permite nova tentativa', (
    t,
  ) async {
    await start(t);
    service.result.complete(
      Suggestion.parse({...example, 'confidence': 'baixa', 'title': ''}),
    );
    await t.pumpAndSettle();
    expect(find.text('adicione um título'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Não foi possível identificar'), findsOneWidget);
    expect(album.writes, 0);
    await t.tap(identify);
    await t.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await t.tap(find.text('Voltar'));
    await t.pumpAndSettle();
  });
  test('Sem espécie incerta, sem JSON incompleto', () {
    expect(Suggestion.parse({...example, 'confidence': 'baixa'}).title, '');
    expect(
      () =>
          Suggestion.parse({...example, 'scientificName': 'Danaus plexippus'}),
      throwsFormatException,
    );
    expect(() => Suggestion.parse({'title': 'Teste'}), throwsFormatException);
  });
}
