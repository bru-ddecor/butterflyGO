import 'package:butterfly_go/widgets/story_collage.dart';
import 'package:butterfly_go/widgets/story_palette.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:butterfly_go/screens/share_card.dart';
import 'package:butterfly_go/widgets/square_photo.dart';
import 'package:butterfly_go/screens/flowers.dart';
import 'dart:io';
import 'package:butterfly_go/screens/home.dart';
import 'package:butterfly_go/screens/camera_screen.dart';
import 'package:butterfly_go/services/account.dart';
import 'package:butterfly_go/services/collection.dart';
import 'package:butterfly_go/services/capture.dart';
import 'package:butterfly_go/theme/app_theme.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class TestLens implements Lens {
  TestLens(this.dir);
  final Directory dir;
  bool denied = false, active = false;
  int count = 0;
  @override
  Future<void> open() async {
    if (denied) throw CameraException('CameraAccessDenied', '');
    active = true;
  }

  @override
  Future<void> close() async {
    active = false;
  }

  @override
  Widget preview() =>
      Image.asset('assets/images/floresta-splash.png', fit: BoxFit.cover);
  @override
  Future<File> shoot() async {
    if (!active) throw StateError('Câmera inativa');
    return File(
      'assets/images/floresta-splash.png',
    ).copySync('${dir.path}/${++count}.png');
  }
}

class TestCollection extends ChangeNotifier implements Collection {
  @override
  final List<Sighting> items = [];
  @override
  Future<void> open() async {}
  @override
  Future<void> sync({bool refresh = false}) async {}
  @override
  Future<void> rename(String id, String value) async {
    items.single.row['title'] = value;
    notifyListeners();
  }

  @override
  bool get readError => false;
  @override
  Future<void> saveNotes(String id, String notes) async {
    items.single.row['notes'] = notes;
    notifyListeners();
  }

  @override
  Future<void> remove(Sighting item) async {
    items.remove(item);
    notifyListeners();
  }

  @override
  Future<void> edit(String id, String title, String description) async {
    items.single.row.addAll({'title': title, 'description': description});
    notifyListeners();
  }

  @override
  Future<void> addFlower(Uint8List png) async {
    items.add(
      Sighting({}, File('assets/images/floresta-splash.png'), pending: true),
    );
    notifyListeners();
  }

  int calls = 0;
  Category? category;
  String? saved;
  @override
  Future<void> add(File source, DateTime taken, Category category) async {
    calls++;
    saved = source.path;
    this.category = category;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final name in ['MaterialIcons', 'DMSans', 'Fraunces']) {
      final loader = FontLoader(name)
        ..addFont(
          rootBundle.load(
            name == 'MaterialIcons'
                ? 'fonts/MaterialIcons-Regular.otf'
                : 'assets/fonts/$name.ttf',
          ),
        );
      await loader.load();
    }
  });
  late Directory dir;
  late TestLens lens;
  late TestCollection album;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('capture-');
    lens = TestLens(dir);
    album = TestCollection();
  });
  tearDown(() => dir.deleteSync(recursive: true));
  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.padding = FakeViewPadding(top: 27);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CameraScreen(
                  profile: const Profile('Bia'),
                  collection: album,
                  lens: lens,
                ),
              ),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    );
    expect(lens.active, false);
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Flor amarela abre álbum, cancelar não adiciona e foto abre ampliada',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      tester.view.padding = FakeViewPadding(top: 27);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: HomeScreen(
            profile: const Profile('Bia'),
            onEdit: () {},
            createCollection: () => TestCollection(),
            createFlowers: () => TestCollection(),
          ),
        ),
      );
      await tester.tap(find.byTooltip(albumName));
      await tester.pumpAndSettle();
      expect(find.text(albumName), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('COLEÇÃO'), findsOneWidget);
      var cancel = true;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: FlowerAlbum(
            album: album,
            pick: () async => cancel ? null : Uint8List(1),
          ),
        ),
      );
      await tester.tap(find.text('Adicionar foto'));
      await tester.pumpAndSettle();
      expect(album.items, isEmpty);
      cancel = false;
      await tester.tap(find.text('Adicionar foto'));
      await tester.pumpAndSettle();
      expect(album.items, hasLength(1));
      await tester.tap(find.byKey(const ValueKey('flower-0')));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byTooltip('Recortar'));
      await tester.pumpAndSettle();
      expect(find.text('Salvar'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(album.items, hasLength(1));
      await tester.tap(find.byTooltip('Apagar foto'));
      await tester.pumpAndSettle();
      expect(find.text('Apagar foto do álbum?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(album.items, hasLength(1));
      await tester.tap(find.byTooltip('Apagar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar'));
      await tester.pumpAndSettle();
      expect(album.items, isEmpty);
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
    },
  );

  testWidgets('Foto e título do card aparecem ao abrir a coleção', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.padding = FakeViewPadding(top: 27);
    addTearDown(tester.view.reset);
    album.items.add(
      Sighting(
        {
          'id': '1',
          'captured_at': '2026-03-14T12:00:00',
          'title': 'não identificado',
          'description': '',
        },
        File('assets/images/floresta-splash.png'),
        pending: true,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: HomeScreen(
          profile: const Profile('Bia'),
          createFlowers: () => TestCollection(),
          createCollection: () => album,
          onEdit: () {},
        ),
      ),
    );
    await tester.tap(find.text('COLEÇÃO'));
    await tester.pumpAndSettle();
    expect(find.text('adicionar título'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Asas azuis');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Asas azuis'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Sincronização pendente')),
      findsOneWidget,
    );
    expect(tester.getTopLeft(find.text('COLEÇÃO')).dy, lessThan(100));
    await tester.runAsync(() async {
      await FileImage(album.items.single.image).evict();
      await precacheImage(
        FileImage(album.items.single.image),
        tester.element(find.byType(HomeScreen)),
      );
    });
    await tester.tap(find.byType(Image).last);
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byType(SquarePhoto));
    expect(size.width, size.height);
    expect(
      find.text('Faça a identificação do bichinho para liberar as informações'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byWidgetPredicate((w) => w is FilledButton).first,
          )
          .onPressed,
      isNull,
    );
    final logo = await tester.runAsync(
      () => decodeImageFromList(
        File('assets/images/logo-butterfly-go.png').readAsBytesSync(),
      ),
    );
    final logoKey = AssetBundleImageKey(
      bundle: rootBundle,
      name: 'assets/images/logo-butterfly-go.png',
      scale: 1,
    );
    imageCache.evict(logoKey);
    imageCache.putIfAbsent(
      logoKey,
      () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: logo!))),
    );
    await tester.pump();
    await tester.tap(find.text('Criar lembrança com moldura'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('Salvar na galeria'), findsOneWidget);
    expect(find.text('14 · mar · 2026'), findsNothing);
    await tester.tap(find.text('Mostrar data da foto'));
    await tester.pumpAndSettle();
    expect(find.text('14 · mar · 2026'), findsOneWidget);
    await tester.tap(find.text('Bosque'));
    await tester.pumpAndSettle();
    expect(find.text('14 · mar · 2026'), findsOneWidget);
    await tester.tap(find.text('Orvalho'));
    await tester.pumpAndSettle();
    expect(find.text('14 · mar · 2026'), findsOneWidget);
    for (final name in ['Jardim', 'Luar']) {
      final chip = find.text('Story · $name');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      final print = find.byType(MemoryPrint);
      await tester.ensureVisible(print);
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.ancestor(of: print, matching: find.byType(RepaintBoundary)).first,
      );
      final image = await tester.runAsync(() async {
        final result = await boundary.toImage(
          pixelRatio: 1080 / boundary.size.width,
        );
        final data = await result.toByteData(format: ui.ImageByteFormat.png);
        result.dispose();
        return data!;
      });
      expect(image!.getUint32(16), 1080);
      expect(image.getUint32(20), 1920);
    }
    Future<void> select(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(find.text('Cor · Mata'), findsOneWidget);
    expect(StoryTone.values.length, greaterThanOrEqualTo(10));
    await select(find.byTooltip('Lavanda'));
    expect(
      tester.widget<MemoryPrint>(find.byType(MemoryPrint)).tone,
      StoryTone.lavanda,
    );
    await select(find.text('Story · Colagem'));
    final preview = find.byType(StoryCollage);
    expect(tester.widget<StoryCollage>(preview).tone, StoryTone.lavanda);
    final saveButton = find.ancestor(
      of: find.text('Salvar na galeria'),
      matching: find.byWidgetPredicate((w) => w is FilledButton),
    );
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);
    final slots = tester.widget<StoryCollage>(preview).photos;
    expect(slots.first, FileImage(album.items.single.image));
    expect(slots.last, same(slots.first));
    expect(slots.whereType<ImageProvider>(), hasLength(2));
    for (final n in [1, 4]) {
      await select(find.bySemanticsLabel(RegExp('Foto do card, posição $n')));
      expect(find.text('Escolher foto'), findsNothing);
    }
    await select(find.bySemanticsLabel('Adicionar foto 2'));
    expect(find.text('Galeria do celular'), findsOneWidget);
    await select(find.text('Flores'));
    expect(find.text('Ainda não há fotos aqui.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final provider = ResizeImage(
      FileImage(album.items.single.image),
      width: 1440,
      height: 1440,
      policy: ResizeImagePolicy.fit,
    );
    await tester.runAsync(() async {
      await precacheImage(provider, tester.element(preview));
    });
    for (int n = 2; n <= 3; n++) {
      expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);
      await select(find.bySemanticsLabel('Adicionar foto $n'));
      await select(find.bySemanticsLabel('Escolher foto 1'));
    }
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);
    final before = tester.widget<StoryCollage>(preview).photos;
    await select(find.bySemanticsLabel(RegExp('Trocar foto 2')));
    expect(find.text('Escolher foto'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.widget<StoryCollage>(preview).photos, equals(before));
    expect(find.byType(InteractiveViewer), findsNWidgets(4));
    await select(find.byTooltip('Terracota'));
    expect(tester.widget<StoryCollage>(preview).tone, StoryTone.terracota);
    await tester.ensureVisible(preview);
    await tester.pumpAndSettle();
    final output = tester.renderObject<RenderRepaintBoundary>(
      find.ancestor(of: preview, matching: find.byType(RepaintBoundary)).first,
    );
    final pixels = await tester.runAsync(() async {
      final image = await output.toImage(pixelRatio: 1080 / output.size.width);
      final size = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      return size;
    });
    expect(pixels, const Size(1080, 1920));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar card'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).last,
      'No jardim, depois da chuva.',
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('No jardim, depois da chuva.'), findsOneWidget);
    await tester.ensureVisible(find.text('Minhas anotações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Minhas anotações'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Vi de manhã, na trilha perto de casa.',
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Vi de manhã, na trilha perto de casa.'), findsOneWidget);
    expect(find.text('No jardim, depois da chuva.'), findsOneWidget);
    await tester.drag(find.text('Minhas anotações'), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Apagar card'));
    await tester.pumpAndSettle();
    expect(find.text('Apagar card da coleção?'), findsOneWidget);
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    expect(album.items, isEmpty);
    expect(find.text('COLEÇÃO'), findsOneWidget);
  });
  testWidgets('Permissão negada, nova tentativa e cancelamento', (
    tester,
  ) async {
    lens.denied = true;
    await open(tester);
    expect(find.textContaining('Permita o acesso'), findsOneWidget);
    lens.denied = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(lens.active, true);
    await tester.tap(find.bySemanticsLabel('Fotografar'));
    await tester.pumpAndSettle();
    expect(lens.count, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(lens.active, false);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(lens.active, true);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(lens.active, false);
    expect(album.calls, 0);
    await verifyCleanup(tester, dir);
  });
  testWidgets('Rajada, escolha, categoria obrigatória e confirmação única', (
    tester,
  ) async {
    await open(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Fotografar')),
    );
    await tester.pump(const Duration(milliseconds: 720));
    await finger.up();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(lens.count, greaterThan(1));
    final total = lens.count;
    await tester.pump(const Duration(milliseconds: 300));
    expect(lens.count, total);
    await tester.tap(find.bySemanticsLabel('Foto 1'));
    await tester.pumpAndSettle();
    expect(lens.active, false);
    expect(album.calls, 0);
    await tester.tap(find.text('Usar esta foto'));
    await tester.pumpAndSettle();
    final add = find.text('Adicionar à coleção');
    await tester.tap(add);
    expect(album.calls, 0);
    await tester.tap(find.text('Borboletas'));
    await tester.pumpAndSettle();
    expect(album.calls, 0);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(album.category, Category.butterfly);
    expect(album.saved, endsWith('/1.png'));
    expect(album.calls, 1);
    expect(find.text('Abrir'), findsOneWidget);
    await verifyCleanup(tester, dir);
  });
}

Future<void> verifyCleanup(WidgetTester tester, Directory dir) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 20 && dir.listSync().isNotEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(dir.listSync(), isEmpty);
  });
}
