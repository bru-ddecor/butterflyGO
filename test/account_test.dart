import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:butterfly_go/services/account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  test(
    'Cliente Supabase grava o nome e a foto na pasta privada da conta e relê o perfil',
    () async {
      const id = '11111111-1111-1111-1111-111111111111';
      final bytes = Uint8List.fromList([137, 80, 78, 71]);
      final calls = <String>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test',
        httpClient: MockClient((request) async {
          final path = request.url.path;
          calls.add('${request.method} $path');
          if (path == '/rest/v1/profiles') {
            if (request.method == 'POST') {
              expect(jsonDecode(request.body), {
                'id': id,
                'display_name': 'Sol',
                'avatar_path': '$id/avatar.png',
              });
              return http.Response(
                jsonEncode({'id': id}),
                201,
                request: request,
              );
            }
            expect(request.url.queryParameters['id'], 'eq.$id');
            return http.Response(
              jsonEncode([
                {'display_name': 'Sol', 'avatar_path': '$id/avatar.png'},
              ]),
              200,
              request: request,
            );
          }
          expect(path, endsWith('/avatars/$id/avatar.png'));
          if (request.method == 'POST') {
            expect(request.headers['x-upsert'], 'true');
            return http.Response(
              jsonEncode({'Key': 'avatars/$id/avatar.png'}),
              200,
              request: request,
            );
          }
          return http.Response.bytes(bytes, 200, request: request);
        }),
      );
      addTearDown(client.dispose);
      final service = SupabaseAccount(client);
      await service.save(id, 'Sol', null, bytes);
      final result = await service.load(id);
      expect(result?.name, 'Sol');
      expect(result?.photo, bytes);
      expect(calls.length, 4);
    },
  );
}
