import 'dart:convert';
import 'dart:io';
import 'package:butterfly_go/services/card_cloud.dart';
import 'package:butterfly_go/services/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'Supabase envia flores somente para a pasta e a tabela do álbum',
    () async {
      const owner = '11111111-1111-1111-1111-111111111111';
      const path = '$owner/22222222-2222-2222-2222-222222222222.png';
      final row = {
        'id': '22222222-2222-2222-2222-222222222222',
        'user_id': owner,
        'photo_path': path,
        'captured_at': DateTime.utc(2026).toIso8601String(),
      };
      final dir = await Directory.systemTemp.createTemp('flower-cloud');
      addTearDown(() => dir.delete(recursive: true));
      final file = await File('${dir.path}/photo.png').writeAsBytes([1, 2, 3]);
      final calls = <String>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test',
        httpClient: MockClient((req) async {
          final url = req.url.path;
          if (url == '/auth/v1/token') {
            return http.Response(
              jsonEncode({
                'access_token': 'test',
                'token_type': 'bearer',
                'expires_in': 3600,
                'user': {
                  'id': owner,
                  'aud': 'authenticated',
                  'created_at': DateTime.utc(2026).toIso8601String(),
                },
              }),
              200,
              request: req,
            );
          }
          calls.add(req.method);
          if (url == '/rest/v1/flower_photos') {
            if (req.method == 'POST') {
              expect(jsonDecode(req.body), row);
              return http.Response('', 201, request: req);
            }
            expect(req.url.queryParameters['user_id'], 'eq.$owner');
            if (req.method == 'DELETE') {
              expect(req.url.queryParameters['id'], 'eq.${row['id']}');
              return http.Response('', 204, request: req);
            }
            return http.Response(jsonEncode([row]), 200, request: req);
          }
          if (req.method == 'DELETE') {
            expect(url, endsWith('/object/flower-photos'));
            expect(jsonDecode(req.body)['prefixes'], [path]);
            return http.Response('[]', 200, request: req);
          }
          expect(url, endsWith('/flower-photos/$path'));
          if (req.method == 'POST') {
            return http.Response(
              jsonEncode({'Key': 'flower-photos/$path'}),
              200,
              request: req,
            );
          }
          return http.Response.bytes([1, 2, 3], 200, request: req);
        }),
      );
      addTearDown(client.dispose);
      final cloud = SupabaseCards.flowers(client, owner);
      final photo = Sighting(row, file);
      await expectLater(cloud.upload(photo), throwsA(isA<AuthException>()));
      await client.auth.signInWithPassword(
        email: 'user@example.invalid',
        password: 'test',
      );
      await cloud.upload(photo);
      expect(await cloud.rows().toList(), [row]);
      expect(await cloud.download(path), [1, 2, 3]);
      await cloud.deleteItem(photo.id, [path]);
      expect(calls, ['POST', 'POST', 'GET', 'GET', 'GET', 'DELETE', 'DELETE']);
    },
  );
}
