import 'dart:convert';
import 'package:butterfly_go/services/verses.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  http.Response json(Object data) =>
      http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
  test(
    'ARC tem prioridade, sem repetição seguida mesmo reabrindo a home',
    () async {
      final ids = <String>[];
      final client = MockClient((r) async {
        expect(r.headers['x-yvp-app-key'], 'test');
        if (r.url.path == '/v1/bibles') {
          expect(r.url.queryParameters['language_ranges[]'], 'pt');
          return json({
            'data': [
              {'id': 1, 'abbreviation': 'NTLH'},
              {'id': 2, 'localized_abbreviation': 'ARC'},
            ],
          });
        }
        expect(r.url.path, startsWith('/v1/bibles/2/passages/'));
        ids.add(r.url.pathSegments.last);
        return json({
          'content': '  Mensagem\n completa. ',
          'reference': 'Livro 1:2',
        });
      });
      for (var i = 0; i < 12; i++) {
        final verse = await Verses('test', client).next();
        expect(verse?.text, 'Mensagem completa.');
        expect(verse?.reference, 'Livro 1:2 · ARC');
        if (i > 0) expect(ids[i], isNot(ids[i - 1]));
      }
    },
  );
  test(
    'NTLH se ARC indisponível, descarta trecho incompleto sem truncar',
    () async {
      var count = 0;
      final verses = Verses(
        'test',
        MockClient((r) async {
          if (r.url.path == '/v1/bibles') {
            return json({
              'data': [
                {'id': 1, 'abbreviation': 'NTLH'},
                {'id': 2, 'abbreviation': 'ARC'},
              ],
            });
          }
          if (r.url.path.startsWith('/v1/bibles/2/')) {
            return http.Response('', 403);
          }
          return json({
            'content': count++ == 0 ? 'Uma frase,' : 'Uma frase completa.',
            'reference': 'Livro 1:2',
          });
        }),
      );
      expect(await verses.next(), (
        text: 'Uma frase completa.',
        reference: 'Livro 1:2 · NTLH',
      ));
    },
  );
  test(
    'Falha de rede ou catálogo sem tradução aprovada preserva o exemplo',
    () async {
      for (final client in [
        MockClient((_) async => throw http.ClientException('offline')),
        MockClient(
          (_) async => json({
            'data': [
              {'id': 3, 'abbreviation': 'Outra'},
            ],
          }),
        ),
      ]) {
        expect(await Verses('test', client).next(), isNull);
      }
    },
  );
}
