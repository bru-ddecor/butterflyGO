import '../widgets/identify_button.dart';
import '../services/identification.dart';
import 'share_card.dart';
import '../widgets/square_photo.dart';
import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../widgets/delete_button.dart';
import '../theme/app_theme.dart';

class CardDetail extends StatefulWidget {
  const CardDetail(
    this.collection,
    this.id, {
    super.key,
    this.flowers,
    this.service = const SupabaseIdentification(),
  });
  final IdentificationService service;
  final Collection collection;
  final Collection? flowers;
  final String id;

  @override
  State<CardDetail> createState() => _CardDetailState();
}

class _CardDetailState extends State<CardDetail> {
  bool unidentified = false;
  Collection get collection => widget.collection;
  String get id => widget.id;

  Future<void> edit(BuildContext context, Sighting item) async {
    var title = item.editableTitle;
    var description = item.row['description'] as String;
    final save = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Editar card', style: greetingStyle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: title,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'adicione um título',
              ),
              onChanged: (s) => title = s,
            ),
            TextFormField(
              initialValue: description,
              decoration: const InputDecoration(labelText: 'Descrição'),
              minLines: 3,
              maxLines: 7,
              onChanged: (s) => description = s,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (save != true || !context.mounted) return;
    try {
      await collection.edit(id, title, description);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar o card.')),
        );
      }
    }
  }

  Future<void> editNotes(BuildContext context, Sighting item) async {
    var notes = item.notes;
    final result = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Minhas anotações', style: greetingStyle),
        content: TextFormField(
          initialValue: notes,
          autofocus: true,
          minLines: 4,
          maxLines: 10,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Escreva sobre esta foto…',
          ),
          onChanged: (s) => notes = s,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, notes),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    try {
      await collection.saveNotes(id, result);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar as anotações.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: collection,
    builder: (context, _) {
      final item = collection.items.where((s) => s.id == id).firstOrNull;
      if (item == null) return const SizedBox.shrink();
      final description = item.row['description'] as String;
      final category = Category.values
          .where((c) => c.key == item.row['category'])
          .firstOrNull;
      return Scaffold(
        backgroundColor: const Color(0xfff9f8ed),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: forest,
          leading: const CloseButton(),
          title: Text(category?.label ?? 'Coleção', style: greetingStyle),
          actions: [
            IconButton(
              tooltip: 'Editar card',
              onPressed: () => edit(context, item),
              icon: const Icon(Icons.edit_outlined),
            ),
            DeleteButton(collection: collection, item: item),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              SquarePhoto(item.image, key: ValueKey(item.image.path)),
              const SizedBox(height: 10),
              ShareCardButton(
                item,
                cards: collection.items,
                flowers: widget.flowers?.items ?? [],
              ),
              const SizedBox(height: 16),
              Text(
                item.editableTitle.isEmpty ? 'adicione um título' : item.title,
                style: verseStyle.copyWith(color: forest),
              ),
              if (unidentified) ...[
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: true,
                  child: const Row(
                    children: [
                      Icon(Icons.error_outline, color: Color(0xff99462e)),
                      SizedBox(width: 8),
                      Expanded(child: Text('Não foi possível identificar')),
                    ],
                  ),
                ),
              ],
              if (description.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.5,
                    color: forest,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              IdentifyButton(
                item,
                collection,
                service: widget.service,
                onOutcome: (applied) => setState(() => unidentified = !applied),
              ),
              if (!unidentified && description.trim().isEmpty) ...[
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xffe5f1ee),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informações e curiosidades',
                        style: TextStyle(
                          color: forest,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Faça a identificação do bichinho para liberar as informações',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: forest,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 12),
              Material(
                color: const Color(0xffeef0dd),
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => editNotes(context, item),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Minhas anotações',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: forest,
                                ),
                              ),
                            ),
                            Icon(Icons.edit_outlined, color: forest, size: 18),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.notes.isEmpty
                              ? 'Escreva sobre esta foto…'
                              : item.notes,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            color: forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
