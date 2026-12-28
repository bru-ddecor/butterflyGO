import 'package:mime/mime.dart';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'collection.dart';

class SupabaseCards implements CardCloud {
  SupabaseCards(this.client, this.owner) : flowers = false;
  SupabaseCards.flowers(this.client, this.owner) : flowers = true;
  final bool flowers;
  String get table => flowers ? 'flower_photos' : 'cards';
  String get bucket => flowers ? 'flower-photos' : 'insect-photos';
  final SupabaseClient client;
  final String owner;
  void _check() {
    if (client.auth.currentUser?.id != owner) {
      throw const AuthException('Sessão alterada');
    }
  }

  @override
  Future<void> upload(Sighting card) async {
    _check();
    await client.storage
        .from(bucket)
        .upload(
          card.path,
          card.image,
          fileOptions: FileOptions(
            upsert: true,
            contentType: lookupMimeType(card.path),
          ),
        );
    _check();
    // Repetir uma sincronização interrompida não deve duplicar nem redefinir o título.
    await client
        .from(table)
        .upsert(card.row, onConflict: 'id', ignoreDuplicates: !flowers);
    if (flowers && card.previousPaths.isNotEmpty) {
      _check();
      final old = card.previousPaths
          .where((p) => p.startsWith('$owner/${card.id}') && p != card.path)
          .toList();
      if (old.isNotEmpty) await client.storage.from(bucket).remove(old);
    }
  }

  @override
  Future<void> deleteItem(String id, List<String> paths) async {
    _check();
    final current = await client
        .from(table)
        .select('photo_path')
        .eq('user_id', owner)
        .eq('id', id)
        .maybeSingle();
    final files = {
      ...paths,
      if (current != null) current['photo_path'] as String,
    };
    if (files.any(
      (path) =>
          !path.startsWith('$owner/$id.') && !path.startsWith('$owner/$id-'),
    )) {
      throw const FormatException('Caminho inesperado');
    }
    _check();
    await client.storage.from(bucket).remove(files.toList());
    _check();
    await client.from(table).delete().eq('user_id', owner).eq('id', id);
  }

  @override
  Future<void> updateTitle(Sighting card) async {
    _check();
    await client
        .from(table)
        .update({
          'title': card.title,
          'description': card.row['description'],
          if (card.row.containsKey('notes')) 'notes': card.notes,
        })
        .eq('user_id', owner)
        .eq('id', card.id)
        .select('id')
        .single();
  }

  @override
  Stream<Map<String, dynamic>> rows() async* {
    for (var start = 0; ; start += 100) {
      _check();
      final page = await client
          .from(table)
          .select(
            flowers
                ? 'id,user_id,photo_path,captured_at'
                : 'id,user_id,photo_path,category,captured_at,title,description,notes',
          )
          .eq('user_id', owner)
          .order('captured_at')
          .order('id')
          .range(start, start + 99);
      yield* Stream.fromIterable(page);
      if (page.length < 100) break;
    }
  }

  @override
  Future<Uint8List> download(String path) {
    _check();
    return client.storage.from(bucket).download(path);
  }
}
