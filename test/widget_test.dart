import 'package:butterfly_go/screens/about_project.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:butterfly_go/services/account.dart';
import 'package:flutter/material.dart';
import 'package:butterfly_go/main.dart';
import 'package:butterfly_go/screens/camera_screen.dart';
import 'package:butterfly_go/widgets/header.dart';
import 'package:butterfly_go/services/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  setUpAll(() async {
    final icons = FontLoader("MaterialIcons")
      ..addFont(rootBundle.load("fonts/MaterialIcons-Regular.otf"));
    await icons.load();
    for (final family in ["DMSans", "Fraunces"]) {
      final loader = FontLoader(family)
        ..addFont(
          rootBundle.load("assets/fonts/${family.replaceAll(" ", "")}.ttf"),
        );
      await loader.load();
    }
  });
  testWidgets('Apoio opcional copia somente a chave do teste', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProjectSheet('teste@example.org')),
      ),
    );
    await tester.ensureVisible(find.text('Copiar chave Pix'));
    await tester.tap(find.text('Copiar chave Pix'));
    await tester.pumpAndSettle();
    expect(copied, 'teste@example.org');
    expect(find.text('Chave Pix copiada.'), findsOneWidget);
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
      expect(greeting(entry.key), '${entry.value}!');
      expect(greeting(entry.key, '   '), '${entry.value}!');
      expect(greeting(entry.key, 'Bia'), '${entry.value}, Bia!');
    }
  });
  testWidgets('Sessão restaurada, falha de rede, edição e saída', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final account = fake()
      ..userId = '1'
      ..profile = const Profile('Bia')
      ..fail = true;
    await tester.pumpWidget(ButterflyGoApp(account: account));
    await tester.pumpAndSettle();
    expect(find.text('Google'), findsNothing);
    account.fail = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Bia!'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Editar perfil')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sol');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Sol!'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Editar perfil')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sobre o Butterfly GO!'));
    await tester.pumpAndSettle();
    expect(find.text('Por trás do Butterfly GO!'), findsOneWidget);
    expect(
      find.text('Copiar chave Pix'),
      testPix.isEmpty ? findsNothing : findsOneWidget,
    );
    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    expect(find.text('Google'), findsOneWidget);
  });
  for (final size in [const Size(402, 874), const Size(320, 568)]) {
    testWidgets('Fluxo completo em $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ButterflyGoApp(account: fake()));
      expect(find.text('Google'), findsNothing);
      expect(find.text('Desenvolvido por Bruna Tironi'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Desenvolvido por Bruna Tironi'), findsOneWidget);
      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();
      expect(find.text('Vamos nos conhecer?'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Informe seu nome ou apelido.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), ' Bia ');
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Tentar carregar o versículo'), findsOneWidget);
      expect(find.bySemanticsLabel('Butterfly GO!'), findsOneWidget);
      final invite = find.text(
        'Nenhum bichinho por aqui ainda. Tire sua primeira foto e comece sua coleção.',
      );
      expect(invite, findsNothing);
      expect(find.bySemanticsLabel('Menu'), findsNothing);
      expect(
        find.textContaining(RegExp(r'^(Bom dia|Boa tarde|Boa noite), Bia!$')),
        findsOneWidget,
      );
      await tester.tap(find.text('COLEÇÃO'));
      await tester.pumpAndSettle();
      expect(invite, findsOneWidget);
      await tester.drag(find.text("COLEÇÃO"), const Offset(0, 120));
      await tester.pumpAndSettle();
      expect(invite, findsNothing);
      await tester.tap(find.bySemanticsLabel('Câmera'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CameraScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      expect(invite, findsNothing);
      await tester.drag(find.text('COLEÇÃO'), const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(invite, findsOneWidget);
      expect(tester.getTopLeft(find.text('COLEÇÃO')).dy, lessThan(100));
    });
  }
}

FakeAccount fake() {
  final account = FakeAccount();
  addTearDown(account.events.close);
  return account;
}

class FakeAccount implements Account {
  @override
  Collection flowers(String id) => TestCollection();
  @override
  Collection collection(String id) => TestCollection();
  final events = StreamController<String?>.broadcast();
  @override
  String? userId;
  Profile? profile;
  bool fail = false;
  @override
  Stream<String?> get changes => events.stream;
  @override
  Future<void> login() async {
    events.add(userId = '1');
  }

  @override
  Future<void> logout() async {
    events.add(userId = null);
  }

  @override
  Future<Profile?> load(String id) async {
    if (fail) throw Exception();
    return profile;
  }

  @override
  Future<Profile> save(
    String id,
    String name,
    Profile? current,
    Uint8List? photo,
  ) async => profile = Profile(name, photo: photo);
}

class TestCollection extends ChangeNotifier implements Collection {
  @override
  List<Sighting> get items => [];
  @override
  bool get readError => false;
  @override
  Future<void> open() async {}
  @override
  Future<void> sync({bool refresh = false}) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
