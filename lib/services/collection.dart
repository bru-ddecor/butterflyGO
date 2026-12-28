import 'dart:ui' as ui;
import 'package:mime/mime.dart';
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
    this.ratio = 1,
    this.previousPaths = const [],
    this.pending = false,
    this.titlePending = false,
  });
  final Map<String, dynamic> row;
  final double ratio;
  List<String> previousPaths;
  final File image;
  bool pending, titlePending;
  String get notes => row['notes'] as String? ?? '';
  String get editableTitle => title == 'não identificado' ? '' : title;
  String get id => row['id'] as String;
  DateTime get date => DateTime.parse(row['captured_at'] as String);
  String get title => row['title'] as String;
  String get path => row['photo_path'] as String;
}

abstract interface class CardCloud {
  Future<void> deleteItem(String id, List<String> paths);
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
  String _extension(String path) {
    if (!_flowers) return 'jpg';
    final ext = path.split('.').last.toLowerCase();
    if (!RegExp(r'^[a-z0-9]{2,6}$').hasMatch(ext)) {
      throw const FormatException();
    }
    return ext;
  }

  Future<double> _ratio(Uint8List bytes) async {
    if (!_flowers) return 1;
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        return descriptor.width / descriptor.height;
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  final String owner;
  final Future<Directory> Function() root;
  final CardCloud cloud;
  final _deletions = <String, List<String>>{};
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

  String _filename(String id, String path) {
    final name = path.split('/').last;
    if (_flowers &&
        name.startsWith('$id-') &&
        name.endsWith('.png') &&
        Uuid.isValidUUID(
          fromString: name.substring(id.length + 1, name.length - 4),
        )) {
      return name;
    }
    return '$id.${_extension(path)}';
  }

  Future<void> replaceFlower(Sighting old, Uint8List bytes) async {
    if (!_flowers || _items[old.id] != old) {
      throw StateError('Foto indisponível');
    }
    final ratio = await _ratio(bytes);
    final name = '${old.id}-${const Uuid().v4()}.png';
    final file = await File(
      '${(await directory).path}/$name',
    ).writeAsBytes(bytes, flush: true);
    final edited = Sighting(
      {...old.row, 'photo_path': '$owner/$name'},
      file,
      ratio: ratio,
      previousPaths: [...old.previousPaths, old.path],
    );
    try {
      await _record(edited, true, replacing: old);
    } catch (_) {
      await file.delete();
      rethrow;
    }
    unawaited(sync());
  }

  Future<void> open() async {
    try {
      final dir = await directory;
      await for (final f in dir.list()) {
        if (f is! File || !f.path.endsWith('.json')) continue;
        try {
          final data = jsonDecode(await f.readAsString());
          if (data['deleted'] == true) {
            if (data['owner'] == owner &&
                Uuid.isValidUUID(fromString: data['id'])) {
              _deletions[data['id']] = List<String>.from(data['paths']);
            }
            continue;
          }
          final name = _filename(data['row']['id'], data['row']['photo_path']);
          final file = File('${dir.path}/$name');
          final card = Sighting(
            data['row'],
            file,
            ratio:
                data['ratio'] ??
                (_flowers ? await _ratio(await file.readAsBytes()) : 1.0),
            pending: data['pending'],
            previousPaths: List<String>.from(data['previousPaths'] ?? []),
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

  // A confirmação substitui o JSON do item por uma exclusão pendente, mesmo offline.
  Future<void> remove(Sighting item) async {
    final write = _writes.then((_) async {
      if (_closed || _items[item.id] != item) {
        throw StateError('Este item mudou.');
      }
      final paths = [item.path, ...item.previousPaths];
      final path = '${(await directory).path}/${item.id}.json';
      final tmp = File('$path.tmp');
      await tmp.writeAsString(
        jsonEncode({
          'deleted': true,
          'owner': owner,
          'id': item.id,
          'paths': paths,
        }),
        flush: true,
      );
      await tmp.rename(path);
      _deletions[item.id] = paths;
      _items.remove(item.id);
      _changed();
    });
    _writes = write.catchError((Object _) {});
    await write;
    unawaited(sync());
  }

  Future<void> _flushDeletes() async {
    for (final entry in _deletions.entries.toList()) {
      if (_closed) return;
      try {
        final dir = await directory;
        for (final path in entry.value) {
          final file = File('${dir.path}/${_filename(entry.key, path)}');
          if (await file.exists()) await file.delete();
        }
        await cloud.deleteItem(entry.key, entry.value);
        await File('${dir.path}/${entry.key}.json').delete();
        _deletions.remove(entry.key);
      } on Exception {
        // Tentar novamente ao reconectar, sem restaurar a foto durante a leitura.
      }
    }
  }

  Future<void> saveNotes(String id, String notes) async {
    if (_flowers) throw StateError('Álbum sem anotações');
    final old = _items[id]!;
    if (notes == old.notes) return;
    final edited = Sighting(
      {...old.row, 'notes': notes},
      old.image,
      titlePending: true,
    );
    await _record(edited, old.pending, replacing: old);
    unawaited(sync());
  }

  Future<void> rename(String id, String value) =>
      edit(id, value, _items[id]!.row['description'] as String);
  Future<void> edit(String id, String value, String description) async {
    if (_flowers) throw StateError("Álbum sem títulos");
    final old = _items[id]!;
    final title = value.trim().isEmpty ? old.title : value.trim();
    if (title == old.title && description.trim() == old.row['description']) {
      return;
    }
    final edited = Sighting(
      {...old.row, 'title': title, 'description': description.trim()},
      old.image,
      titlePending: true,
    );
    await _record(edited, old.pending, replacing: old);
    unawaited(sync());
  }

  // Uma resposta atrasada do servidor não pode apagar uma edição local mais recente.
  Future<void> _writes = Future.value();
  Future<void> _record(
    Sighting card,
    bool pending, {
    bool acknowledged = false,
    Sighting? replacing,
  }) {
    final write = _writes.then((_) async {
      if (replacing != null && _items[card.id] != replacing) {
        throw StateError("Foto alterada");
      }
      if (acknowledged && _items[card.id] != card) return;
      final titlePending = !acknowledged && card.titlePending;
      final path = '${(await directory).path}/${card.id}.json';
      final tmp = File('$path.tmp');
      await tmp.writeAsString(
        jsonEncode({
          'row': card.row,
          if (_flowers) 'ratio': card.ratio,
          if (pending && card.previousPaths.isNotEmpty)
            'previousPaths': card.previousPaths,
          'pending': pending,
          'titlePending': titlePending,
        }),
        flush: true,
      );
      await tmp.rename(path);
      if (!pending) card.previousPaths = [];
      card.pending = pending;
      card.titlePending = titlePending;
      _items[card.id] = card;
      _changed();
      if (replacing != null && replacing.image.path != card.image.path) {
        try {
          await replacing.image.delete();
        } on FileSystemException {
          /* A nova versão já foi gravada. */
        }
      }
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

  Future<void> addFlower(Uint8List bytes) async {
    if (!_flowers) throw StateError('Use o álbum de flores');
    final id = const Uuid().v4();
    final ratio = await _ratio(bytes);
    final mime = lookupMimeType('', headerBytes: bytes);
    if (mime == null || !mime.startsWith('image/')) {
      throw const FormatException();
    }
    final ext = mime == 'image/jpeg' ? 'jpg' : extensionFromMime(mime);
    final image = await File(
      '${(await directory).path}/$id.$ext',
    ).writeAsBytes(bytes, flush: true);
    await _insert(id, image, DateTime.now(), {}, ratio: ratio);
  }

  Future<void> _insert(
    String id,
    File image,
    DateTime taken,
    Map<String, dynamic> details, {
    double ratio = 1,
  }) async {
    final card = Sighting(
      {
        'id': id,
        'user_id': owner,
        'photo_path': '$owner/${image.uri.pathSegments.last}',
        'captured_at': taken.toUtc().toIso8601String(),
        ...details,
      },
      image,
      ratio: ratio,
    );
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
    await _flushDeletes();
    for (final card in items.where((c) => c.pending || c.titlePending)) {
      if (_closed) return;
      try {
        if (_items[card.id] != card) continue;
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
        final prior = _items[id];
        if (!_flowers &&
            prior != null &&
            !_deletions.containsKey(id) &&
            !prior.pending &&
            !prior.titlePending &&
            prior.path == path &&
            row['user_id'] == owner &&
            (prior.notes != (row['notes'] ?? '') ||
                prior.title != row['title'] ||
                prior.row['description'] != row['description'])) {
          await _record(Sighting(row, prior.image), false, replacing: prior);
          continue;
        }
        if (_deletions.containsKey(id) ||
            (prior != null &&
                (!_flowers || prior.pending || prior.path == path)) ||
            row['user_id'] != owner ||
            !path.startsWith('$owner/') ||
            !Uuid.isValidUUID(fromString: id)) {
          continue;
        }
        try {
          final bytes = await cloud.download(path);
          final ratio = await _ratio(bytes);
          final file = await File(
            '${(await directory).path}/${_filename(id, path)}',
          ).writeAsBytes(bytes, flush: true);
          await _record(
            Sighting(row, file, ratio: ratio),
            false,
            replacing: prior,
          );
        } on Exception {
          _pull = true;
        }
      }
    } on Exception {
      _pull = true;
    }
  }
}
