import 'dart:io';
import 'dart:typed_data';
import 'package:butterfly_go/services/collection.dart';
import 'package:flutter_test/flutter_test.dart';

class Cloud implements CardCloud {
  bool offline = true;
  final cards = <String, Map<String, dynamic>>{};
  final files = <String, Uint8List>{};
  @override
  Future<void> upload(Sighting card) async {
    if (offline) throw const SocketException('offline');
    files[card.path] = await card.image.readAsBytes();
    cards[card.id] = card.row;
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
      second.dispose();
      other.dispose();
      restored.dispose();
    },
  );
}
