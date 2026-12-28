import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'collection.dart';

class SupabaseCards implements CardCloud {
  SupabaseCards(this.client, this.owner);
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
        .from('insect-photos')
        .upload(
          card.path,
          card.image,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    _check();
    // Repetir uma sincronização interrompida não deve duplicar nem redefinir o título.
    await client
        .from('cards')
        .upsert(card.row, onConflict: 'id', ignoreDuplicates: true);
  }

  @override
  Future<void> updateTitle(Sighting card) async {
    _check();
    await client
        .from('cards')
        .update({'title': card.title})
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
          .from('cards')
          .select(
            'id,user_id,photo_path,category,captured_at,title,description',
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
    return client.storage.from('insect-photos').download(path);
  }
}
