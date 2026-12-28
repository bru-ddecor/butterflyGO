import 'dart:io';
import 'dart:typed_data';
import 'package:butterfly_go/services/collection.dart';
import 'package:flutter_test/flutter_test.dart';

class Cloud implements CardCloud {
  bool offline = true;
  int uploads = 0;
  @override
  Future<void> updateTitle(Sighting card) async {
    if (offline) throw const SocketException('offline');
    cards[card.id]!['title'] = card.title;
  }

  final cards = <String, Map<String, dynamic>>{};
  final files = <String, Uint8List>{};
  @override
  Future<void> upload(Sighting card) async {
    if (offline) throw const SocketException('offline');
    uploads++;
    files[card.path] = await card.image.readAsBytes();
    if (card.previousPaths.isNotEmpty) {
      cards[card.id] = Map.of(card.row);
      for (final path in card.previousPaths) {
        files.remove(path);
      }
    }
    cards.putIfAbsent(card.id, () => Map.of(card.row));
  }

  @override
  Future<Uint8List> download(String path) async => files[path]!;
  @override
  Stream<Map<String, dynamic>> rows() => Stream.fromIterable(cards.values);
}

void main() {
  test(
    'Fila sobrevive à reabertura, sincroniza sem duplicação e isola contas',
    () async {
      final dir = await Directory.systemTemp.createTemp('offline-');
      addTearDown(() => dir.delete(recursive: true));
      final cloud = Cloud();
      final file = await File('${dir.path}/camera.jpg').writeAsBytes([1, 2, 3]);
      final first = Collection('a', () async => dir, cloud);
      await first.open();
      final taken = DateTime.utc(2026, 6, 1);
      await first.add(file, taken, Category.other);
      await file.delete();
      expect(first.items.single.pending, true);
      expect(first.items.single.title, 'não identificado');
      expect(first.items.single.row['category'], 'other_insect');
      expect(first.items.single.date, taken);
      expect(cloud.cards, isEmpty);
      first.dispose();
      final second = Collection('a', () async => dir, cloud);
      await second.open();
      final saved = second.items.single;
      expect(await saved.image.readAsBytes(), [1, 2, 3]);
      cloud.offline = false;
      await second.sync();
      await pumpEventQueue();
      expect(saved.pending, false);
      await second.sync(refresh: true);
      expect(cloud.cards.keys, [saved.id]);
      expect(cloud.files.keys, ['a/${saved.id}.jpg']);
      cloud.offline = true;
      await second.rename(saved.id, '  Visitante  ');
      expect(second.items.single.titlePending, true);
      expect(cloud.cards[saved.id]!['title'], 'não identificado');
      second.dispose();
      final reopened = Collection('a', () async => dir, cloud);
      await reopened.open();
      expect(reopened.items.single.title, 'Visitante');
      cloud.offline = false;
      await reopened.sync();
      await pumpEventQueue();
      expect(reopened.items.single.titlePending, false);
      expect(cloud.cards[saved.id]!['title'], 'Visitante');
      expect(cloud.uploads, 1);
      reopened.dispose();
      final other = Collection('b', () async => dir, cloud);
      await other.open();
      await pumpEventQueue();
      expect(other.items, isEmpty);
      final restored = Collection(
        'a',
        () async => Directory('${dir.path}/new'),
        cloud,
      );
      await restored.sync();
      expect(restored.items.single.id, saved.id);
      expect(await restored.items.single.image.readAsBytes(), [1, 2, 3]);
      other.dispose();
      restored.dispose();
    },
  );

  test(
    'Flores persistem offline em pasta própria e voltam da nuvem sem campos de card',
    () async {
      final dir = await Directory.systemTemp.createTemp('flowers-');
      addTearDown(() => dir.delete(recursive: true));
      final cloud = Cloud();
      final flowers = Collection.flowers('a', () async => dir, cloud);
      await flowers.open();
      final original = await File(
        'assets/images/floresta-splash.png',
      ).readAsBytes();
      await flowers.addFlower(original);
      await flowers.sync();
      expect(flowers.items.single.pending, true);
      flowers.dispose();
      final cards = Collection('a', () async => dir, Cloud());
      final other = Collection.flowers('b', () async => dir, Cloud());
      await cards.open();
      await other.open();
      expect(cards.items, isEmpty);
      expect(other.items, isEmpty);
      final reopened = Collection.flowers('a', () async => dir, cloud);
      await reopened.open();
      final photo = reopened.items.single;
      expect(
        photo.row.keys,
        unorderedEquals(['id', 'user_id', 'photo_path', 'captured_at']),
      );
      cloud.offline = false;
      await reopened.sync();
      await reopened.sync(refresh: true);
      expect(photo.pending, false);
      expect(cloud.files.keys, ['a/${photo.id}.png']);
      expect(cloud.uploads, 1);
      final restored = Collection.flowers(
        'a',
        () async => Directory('${dir.path}/new'),
        cloud,
      );
      await restored.sync();
      expect(await restored.items.single.image.readAsBytes(), original);
      expect(restored.items.single.ratio, closeTo(804 / 1748, 0.001));
      cloud.offline = true;
      final crop = await File('assets/images/icone-camera.png').readAsBytes();
      await reopened.replaceFlower(photo, crop);
      await reopened.sync();
      expect(reopened.items.single.id, photo.id);
      expect(reopened.items.single.pending, true);
      reopened.dispose();
      final again = Collection.flowers('a', () async => dir, cloud);
      await again.open();
      expect(await again.items.single.image.readAsBytes(), crop);
      cloud.offline = false;
      await again.sync();
      expect(cloud.cards.keys, [photo.id]);
      expect(cloud.files.values.single, crop);
      await restored.sync(refresh: true);
      expect(await restored.items.single.image.readAsBytes(), crop);
      for (final album in [cards, other, again, restored]) {
        album.dispose();
      }
    },
  );
}
