import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

enum Category {
  butterfly('butterfly', 'Borboletas'),
  other('other_insect', 'Outros bichinhos');

  const Category(this.key, this.label);
  final String key, label;
}

class Sighting {
  Sighting(this.row, this.image, {this.pending = false});
  final Map<String, dynamic> row;
  final File image;
  bool pending;
  String get id => row['id'] as String;
  DateTime get date => DateTime.parse(row['captured_at'] as String);
  String get title => row['title'] as String;
  String get path => row['photo_path'] as String;
}

abstract interface class CardCloud {
  Future<void> upload(Sighting card);
  Stream<Map<String, dynamic>> rows();
  Future<Uint8List> download(String path);
}

// Cada foto é gravada antes do JSON. O JSON publicado por rename confirma o card.
class Collection extends ChangeNotifier {
  Collection(this.owner, this.root, this.cloud);
  final String owner;
  final Future<Directory> Function() root;
  final CardCloud cloud;
  final _items = <String, Sighting>{};
  List<Sighting> get items =>
      _items.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  bool _closed = false, _running = false, _again = false, _pull = true;
  bool readError = false;
  late final Future<Directory> directory = root().then(
    (d) => Directory('${d.path}/cards/$owner').create(recursive: true),
  );
  void _changed() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  Future<void> open() async {
    try {
      final dir = await directory;
      await for (final f in dir.list()) {
        if (f is! File || !f.path.endsWith('.json')) continue;
        try {
          final data = jsonDecode(await f.readAsString());
          final card = Sighting(
            data['row'],
            File('${dir.path}/${data["row"]["id"]}.jpg'),
            pending: data['pending'],
          );
          if (card.row['user_id'] == owner && await card.image.exists()) {
            _items[card.id] = card;
          }
        } catch (_) {
          readError = true;
        }
      }
    } catch (_) {
      readError = true;
    }
    _changed();
    unawaited(sync());
  }

  Future<void> _record(Sighting card, bool pending) async {
    final path = '${(await directory).path}/${card.id}.json';
    final tmp = File('$path.tmp');
    await tmp.writeAsString(
      jsonEncode({'row': card.row, 'pending': pending}),
      flush: true,
    );
    await tmp.rename(path);
    card.pending = pending;
    _items[card.id] = card;
    _changed();
  }

  Future<void> add(File source, DateTime taken, Category category) async {
    final id = const Uuid().v4();
    final image = await source.copy('${(await directory).path}/$id.jpg');
    final card = Sighting({
      'id': id,
      'user_id': owner,
      'photo_path': '$owner/$id.jpg',
      'captured_at': taken.toUtc().toIso8601String(),
      'category': category.key,
      'title': 'não identificado',
      'description': '',
    }, image);
    try {
      await _record(card, true);
    } catch (_) {
      await image.delete();
      rethrow;
    }
    unawaited(sync());
  }

  Future<void> sync({bool refresh = false}) async {
    if (_closed) return;
    if (refresh) _pull = true;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      for (final card in items.where((c) => c.pending)) {
        if (_closed) return;
        try {
          await cloud.upload(card);
          await _record(card, false);
        } on Exception {
          break;
        }
      }
      if (!_pull || _closed) return;
      _pull = false;
      try {
        await for (final row in cloud.rows()) {
          if (_closed) return;
          final id = row['id'] as String;
          final path = row['photo_path'] as String;
          if (_items.containsKey(id) ||
              row['user_id'] != owner ||
              !path.startsWith('$owner/') ||
              !Uuid.isValidUUID(fromString: id)) {
            continue;
          }
          try {
            final bytes = await cloud.download(path);
            final file = await File(
              '${(await directory).path}/$id.jpg',
            ).writeAsBytes(bytes, flush: true);
            await _record(Sighting(row, file), false);
          } on Exception {
            _pull = true;
          }
        }
      } on Exception {
        _pull = true;
      }
    } finally {
      _running = false;
      if (_again) {
        _again = false;
        unawaited(sync());
      }
    }
  }
}
