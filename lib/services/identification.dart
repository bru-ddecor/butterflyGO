import 'package:supabase_flutter/supabase_flutter.dart';
import 'collection.dart';

class IdentificationError implements Exception {
  const IdentificationError(this.message);
  final String message;
}

class Quota {
  const Quota(this.used, this.limit, this.resetAt, {this.temporary = false});
  final int used, limit;
  final DateTime resetAt;
  final bool temporary;
  int get remaining => (limit - used).clamp(0, limit);
  bool get available => remaining > 0 && !temporary;
  factory Quota.parse(Map data) {
    final used = data['used'],
        limit = data['limit'],
        temporary = data['temporary'];
    if (used is! int ||
        used < 0 ||
        limit is! int ||
        limit <= 0 ||
        temporary is! bool) {
      throw const FormatException();
    }
    return Quota(
      used,
      limit,
      DateTime.parse(data['resetAt'] as String).toLocal(),
      temporary: temporary,
    );
  }
}

class Suggestion {
  const Suggestion(this.title, this.description, this.category);
  final String title, description;
  final Category? category;

  factory Suggestion.parse(Map data) {
    String text(Object? value, int length) {
      if (value is! String ||
          value.trim().isEmpty ||
          value.length > length ||
          value.contains('\n')) {
        throw const FormatException();
      }
      return value.trim();
    }

    final level = data['confidence'];
    final category = Category.values
        .where((c) => c.key == data['category'])
        .firstOrNull;
    final scientific = data['scientificName'];
    final facts = data['curiosities'];
    if (!['alta', 'média', 'baixa'].contains(level) ||
        (category == null && data['category'] != null) ||
        (scientific != null &&
            (level != 'alta' ||
                !RegExp(
                  r'^[A-Z][a-z]+ [a-z]+$',
                ).hasMatch(text(scientific, 90)))) ||
        facts is! List ||
        facts.length > 2 ||
        (level != 'baixa' && facts.isEmpty)) {
      throw const FormatException();
    }
    final title = text(data['title'], 70);
    final common = text(data['commonName'], 80);
    final description = text(data['description'], 300);
    if (level == 'baixa') {
      return const Suggestion(
        'Bichinho pelo caminho',
        'Identificação incerta · Confiança baixa\n\nNão foi possível identificar o bichinho com segurança. Tente uma foto mais próxima e nítida.',
        null,
      );
    }
    return Suggestion(
      title,
      [
        '$common${scientific == null ? '' : ' ($scientific)'}',
        'Confiança ${level.toString()} · Sugestão de IA',
        '',
        description,
        '',
        'Curiosidades',
        for (final fact in facts) '• ${text(fact, 180)}',
      ].join('\n'),
      category,
    );
  }
}

abstract interface class IdentificationService {
  Future<Quota> quota(Sighting card);
  Future<Suggestion> identify(Sighting card);
}

class SupabaseIdentification implements IdentificationService {
  const SupabaseIdentification();
  Future<Map> _call(String action, Sighting card) async {
    final client = Supabase.instance.client;
    void checkSession() {
      final uid = client.auth.currentUser?.id;
      if (uid == null || uid != card.row['user_id']) {
        throw const IdentificationError('Entre novamente para identificar.');
      }
    }

    checkSession();
    try {
      final response = await client.functions
          .invoke('identify', body: {'cardId': card.id, 'action': action})
          .timeout(const Duration(seconds: 55));
      checkSession();
      return response.data as Map;
    } on FunctionException catch (error) {
      final data = error.details;
      final code = data is Map ? data['error'] : null;
      throw IdentificationError(switch (code) {
        'card' => 'Aguarde a sincronização deste card e tente novamente.',
        'disabled' => 'A identificação ainda não está disponível.',
        'session' => 'Entre novamente para identificar.',
        'quota' => 'O limite foi atingido. Consulte sua cota novamente.',
        'temporary' =>
          'A identificação está temporariamente indisponível. Tente mais tarde.',
        _ => 'Não foi possível identificar agora. Seu card foi preservado.',
      });
    }
  }

  @override
  Future<Quota> quota(Sighting card) async =>
      Quota.parse((await _call('quota', card))['quota'] as Map);
  @override
  Future<Suggestion> identify(Sighting card) async =>
      Suggestion.parse((await _call('identify', card))['result'] as Map);
}
