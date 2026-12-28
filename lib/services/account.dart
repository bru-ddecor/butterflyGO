import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'collection.dart';
import 'card_cloud.dart';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class Profile {
  const Profile(this.name, {this.photo, this.path});
  final String name;
  final Uint8List? photo;
  final String? path;
}

abstract interface class Account {
  Collection collection(String id);
  Collection flowers(String id);
  String? get userId;
  Stream<String?> get changes;
  Future<void> login();
  Future<void> logout();
  Future<Profile?> load(String id);
  Future<Profile> save(
    String id,
    String name,
    Profile? current,
    Uint8List? photo,
  );
}

class SupabaseAccount implements Account {
  SupabaseAccount(this.client);
  final SupabaseClient client;
  @override
  Collection collection(String id) =>
      Collection(id, getApplicationSupportDirectory, SupabaseCards(client, id));
  @override
  Collection flowers(String id) => Collection.flowers(
    id,
    getApplicationSupportDirectory,
    SupabaseCards.flowers(client, id),
  );
  Future<void> _cache(String id, Profile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'profile.$id',
        jsonEncode({'name': profile.name, 'path': profile.path}),
      );
    } on Exception {
      // Uma falha de cache não invalida um perfil salvo na nuvem.
    }
  }

  @override
  String? get userId => client.auth.currentSession?.user.id;
  @override
  Stream<String?> get changes => client.auth.onAuthStateChange
      .map((event) => event.session?.user.id)
      .distinct();
  @override
  Future<void> login() async {
    final opened = await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'com.bruddecor.butterflygo://login-callback/',
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
    if (!opened) throw StateError('Navegador indisponível');
  }

  @override
  Future<void> logout() => client.auth.signOut(scope: SignOutScope.local);

  @override
  Future<Profile?> load(String id) async {
    try {
      final result = await _fetch(id).timeout(const Duration(seconds: 8));
      if (result != null) await _cache(id, result);
      return result;
    } on AuthException {
      rethrow;
    } on PostgrestException {
      rethrow;
    } on Exception {
      final raw = (await SharedPreferences.getInstance()).getString(
        'profile.$id',
      );
      if (raw == null || userId != id) rethrow;
      final data = jsonDecode(raw);
      return Profile(data['name'], path: data['path']);
    }
  }

  Future<Profile?> _fetch(String id) async {
    final row = await client
        .from('profiles')
        .select('display_name,avatar_path')
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    final path = row['avatar_path'] as String?;
    Uint8List? bytes;
    if (path != null) {
      try {
        bytes = await client.storage.from('avatars').download(path);
      } on Exception {
        // Uma foto indisponível não deve impedir a entrada.
      }
    }
    return Profile(row['display_name'] as String, path: path, photo: bytes);
  }

  @override
  Future<Profile> save(
    String id,
    String name,
    Profile? current,
    Uint8List? photo,
  ) async {
    var path = current?.path;
    if (photo != null) {
      path = '$id/avatar.png';
      await client.storage
          .from('avatars')
          .uploadBinary(
            path,
            photo,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/png',
            ),
          );
    }
    await client
        .from('profiles')
        .upsert({'id': id, 'display_name': name, 'avatar_path': path})
        .select('id')
        .single();
    final result = Profile(name, path: path, photo: photo ?? current?.photo);
    await _cache(id, result);
    return result;
  }
}
