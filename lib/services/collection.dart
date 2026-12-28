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
  Sighting(
    this.row,
    this.image, {
    this.pending = false,
    this.titlePending = false,
  });
  final Map<String, dynamic> row;
  final File image;
  bool pending, titlePending;
  String get editableTitle => title == 'não identificado' ? '' : title;
  String get id => row['id'] as String;
  DateTime get date => DateTime.parse(row['captured_at'] as String);
  String get title => row['title'] as String;
  String get path => row['photo_path'] as String;
}

abstract interface class CardCloud {
  Future<void> updateTitle(Sighting card);
  Future<void> upload(Sighting card);
  Stream<Map<String, dynamic>> rows();
  Future<Uint8List> download(String path);
}

// Cada foto é gravada antes do JSON. O JSON publicado por rename confirma o card.
class Collection extends ChangeNotifier {
  Collection(this.owner, this.root, this.cloud) : _flowers = false;
  Collection.flowers(this.owner, this.root, this.cloud) : _flowers = true;
  final bool _flowers;
  String get _folder => _flowers ? 'flowers' : 'cards';
  String get _extension => _flowers ? 'png' : 'jpg';
  final String owner;
  final Future<Directory> Function() root;
  final CardCloud cloud;
  final _items = <String, Sighting>{};
  List<Sighting> get items =>
      _items.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  bool _closed = false, _again = false, _pull = true;
  bool readError = false;
  late final Future<Directory> directory = root().then(
    (d) => Directory('${d.path}/$_folder/$owner').create(recursive: true),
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
            File('${dir.path}/${data["row"]["id"]}.$_extension'),
            pending: data['pending'],
            titlePending: data['titlePending'] ?? false,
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

  Future<void> rename(String id, String value) async {
    if (_flowers) throw StateError("Álbum sem títulos");
    final old = _items[id]!;
    final title = value.trim();
    if (title.isEmpty || title == old.title) return;
    final edited = Sighting(
      {...old.row, 'title': title},
      old.image,
      titlePending: true,
    );
    await _record(edited, old.pending);
    unawaited(sync());
  }

  // Uma resposta atrasada do servidor não pode apagar uma edição local mais recente.
  Future<void> _writes = Future.value();
  Future<void> _record(
    Sighting card,
    bool pending, {
    bool acknowledged = false,
  }) {
    final write = _writes.then((_) async {
      if (acknowledged && _items[card.id] != card) return;
      final titlePending = !acknowledged && card.titlePending;
      final path = '${(await directory).path}/${card.id}.json';
      final tmp = File('$path.tmp');
      await tmp.writeAsString(
        jsonEncode({
          'row': card.row,
          'pending': pending,
          'titlePending': titlePending,
        }),
        flush: true,
      );
      await tmp.rename(path);
      card.pending = pending;
      card.titlePending = titlePending;
      _items[card.id] = card;
      _changed();
    });
    _writes = write.catchError((Object _) {});
    return write;
  }

  Future<void> add(File source, DateTime taken, Category category) async {
    if (_flowers) throw StateError('Álbum sem categorias');
    final id = const Uuid().v4();
    final image = await source.copy('${(await directory).path}/$id.jpg');
    await _insert(id, image, taken, {
      'category': category.key,
      'title': 'não identificado',
      'description': '',
    });
  }

  Future<void> addFlower(Uint8List png) async {
    if (!_flowers) throw StateError('Use o álbum de flores');
    final id = const Uuid().v4();
    final image = await File(
      '${(await directory).path}/$id.png',
    ).writeAsBytes(png, flush: true);
    await _insert(id, image, DateTime.now(), {});
  }

  Future<void> _insert(
    String id,
    File image,
    DateTime taken,
    Map<String, dynamic> details,
  ) async {
    final card = Sighting({
      'id': id,
      'user_id': owner,
      'photo_path': '$owner/$id.$_extension',
      'captured_at': taken.toUtc().toIso8601String(),
      ...details,
    }, image);
    try {
      await _record(card, true);
    } catch (_) {
      await image.delete();
      rethrow;
    }
    unawaited(sync());
  }

  Future<void>? _running;
  Future<void> sync({bool refresh = false}) async {
    if (_closed) return;
    if (refresh) _pull = true;
    _again = true;
    return _running ??= _drain();
  }

  Future<void> _drain() async {
    try {
      while (_again && !_closed) {
        _again = false;
        await _syncOnce();
      }
    } finally {
      _running = null;
    }
  }

  Future<void> _syncOnce() async {
    for (final card in items.where((c) => c.pending || c.titlePending)) {
      if (_closed) return;
      try {
        if (card.pending) await cloud.upload(card);
        if (card.titlePending) await cloud.updateTitle(card);
        await _record(card, false, acknowledged: true);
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
            '${(await directory).path}/$id.$_extension',
          ).writeAsBytes(bytes, flush: true);
          await _record(Sighting(row, file), false);
        } on Exception {
          _pull = true;
        }
      }
    } on Exception {
      _pull = true;
    }
  }
}
