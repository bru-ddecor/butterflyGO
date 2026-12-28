import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef Verse = ({String text, String reference});

// USFM. Sorteio por referência, sem filtrar por tema ou cortar o texto.
const references = [
  'GEN.1.1',
  'GEN.1.27',
  'EXO.20.12',
  'LEV.19.32',
  'NUM.6.24',
  'DEU.6.5',
  '1SA.2.2',
  '2SA.22.31',
  '1CH.16.34',
  'JOB.28.28',
  'PSA.19.1',
  'PSA.24.1',
  'PSA.34.8',
  'PSA.46.1',
  'PSA.56.3',
  'PSA.90.12',
  'PSA.119.105',
  'PSA.121.2',
  'PSA.150.6',
  'PRO.10.12',
  'PRO.12.18',
  'PRO.15.1',
  'PRO.16.9',
  'PRO.17.17',
  'PRO.18.13',
  'PRO.27.17',
  'ECC.3.1',
  'ECC.7.9',
  'ISA.40.8',
  'ISA.55.6',
  'JER.17.7',
  'HAB.2.14',
  'MAT.5.7',
  'MAT.5.9',
  'MAT.6.21',
  'MAT.7.7',
  'MAT.11.28',
  'MAT.24.35',
  'MRK.8.36',
  'LUK.6.31',
  'LUK.16.10',
  'JHN.3.16',
  'JHN.15.12',
  'ROM.12.15',
  'ROM.12.21',
  '1CO.16.14',
  'GAL.6.2',
  'EPH.4.26',
  'PHP.4.4',
  'COL.3.23',
  '1TH.5.17',
  '2TI.1.7',
  'HEB.13.8',
  'JAS.3.18',
  '1PE.4.9',
  '1JN.4.19',
];

class Verses {
  Verses(this.appKey, this.client);
  static final home = Verses(
    const String.fromEnvironment('YOUVERSION_APP_KEY'),
    http.Client(),
  );
  final String appKey;
  final http.Client client;
  final _random = Random();
  String? _last;
  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> query,
  ) async {
    final response = await client
        .get(
          Uri.https('api.youversion.com', '/v1/bibles$path', query),
          headers: {'x-yvp-app-key': appKey},
        )
        .timeout(const Duration(seconds: 4));
    if (response.statusCode != 200) throw const FormatException();
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<Map<String, int>> _versions() async {
    final versions = <String, int>{};
    String? token;
    do {
      final page = await _get('', {
        'language_ranges[]': 'pt',
        if (token != null) 'page_token': token,
      });
      for (final bible in page['data'] as List) {
        for (final key in ['abbreviation', 'localized_abbreviation']) {
          final name = bible[key]?.toString().trim().toUpperCase();
          if (name == 'ARC' || name == 'NTLH') {
            versions[name!] = bible['id'] as int;
          }
        }
      }
      token = page['next_page_token'] as String?;
    } while (token != null && token.isNotEmpty && versions.length < 2);
    return versions;
  }

  Future<Verse?> next() async {
    if (appKey.isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final last = _last ?? prefs.getString('verse.last');
      final ids = references.where((id) => id != last).toList()
        ..shuffle(_random);
      final versions = await _versions();
      for (final name in ['ARC', 'NTLH']) {
        final version = versions[name];
        if (version == null) continue;
        for (final id in ids.take(3)) {
          try {
            final data = await _get('/$version/passages/$id', {
              'format': 'text',
              'include_notes': 'false',
              'include_headings': 'false',
              'include_verse_numbers': 'false',
            });
            final text = (data['content'] as String)
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
            final reference = (data['reference'] as String).trim();
            if (text.isEmpty ||
                text.length > 200 ||
                reference.isEmpty ||
                text.contains('<') ||
                RegExp(r'[,;:]$').hasMatch(text)) {
              continue;
            }
            _last = id;
            await prefs.setString('verse.last', id);
            return (text: text, reference: '$reference · $name');
          } on FormatException {
            break;
          }
        }
      }
    } catch (_) {
      // A indisponibilidade da API não deve bloquear a home.
    }
    return null;
  }
}
