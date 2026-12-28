import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef Verse = ({
  String id,
  String text,
  String reference,
  String copyright,
  Uri link,
  Uri publisherUrl,
  String publisher,
  String platform,
  String translation,
});

abstract interface class VerseProvider {
  Future<Verse?> next();
}

class NviProvider implements VerseProvider {
  // Algumas respostas repetem o aviso completo. Nunca editar o texto do versículo.
  static String _notice(String raw) {
    final value = raw.trim();
    for (final separator in RegExp(r'\r?\n+').allMatches(value)) {
      final part = value.substring(0, separator.start).trimRight();
      if (part.isNotEmpty &&
          value.substring(separator.end).trimLeft() == part) {
        return part;
      }
    }
    return value;
  }

  NviProvider(this.request);
  final Future<dynamic> Function(String? last) request;
  static final home = NviProvider((last) async {
    final client = Supabase.instance.client;
    if (client.auth.currentSession == null) return null;
    final result = await client.functions.invoke('verse', body: {'last': last});
    return result.data;
  });

  @override
  Future<Verse?> next() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getString('verse.last');
      final data = await request(last).timeout(const Duration(seconds: 12));
      if (data is! Map ||
          data['translation'] != 'NVI' ||
          data['bibleId'] != 129) {
        return null;
      }
      final id = data['id'] as String;
      if (id == last || !RegExp(r'^[A-Z0-9]{3}\.\d+\.\d+$').hasMatch(id)) {
        return null;
      }
      final text = data['text'] as String;
      final reference = data['reference'] as String;
      final copyright = _notice(data['copyright'] as String);
      if ([text, reference, copyright].any((s) => s.trim().isEmpty)) {
        return null;
      }
      await prefs.setString('verse.last', id);
      return (
        id: id,
        publisherUrl: Uri.https('www.biblica.com', '/'),
        publisher: '© Biblica',
        platform: 'YouVersion',
        translation: 'NVI',
        text: text,
        reference: reference,
        copyright: copyright,
        link: Uri.https('www.bible.com', '/pt/bible/129/$id.NVI'),
      );
    } catch (_) {
      return null;
    }
  }
}
