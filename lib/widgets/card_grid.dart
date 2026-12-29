import '../screens/card_detail.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../theme/app_theme.dart';
import 'empty_collection.dart';

class CardGrid extends StatelessWidget {
  const CardGrid(this.collection, {super.key, this.flowers});
  final Collection collection;
  final Collection? flowers;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: collection,
    builder: (_, child) {
      final cards = collection.items;
      if (cards.isEmpty) {
        return collection.readError
            ? const Center(
                child: Text('Não foi possível abrir a coleção.', style: label),
              )
            : const EmptyCollection();
      }
      return GridView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: cards.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 144,
        ),
        itemBuilder: (_, i) {
          final card = cards[i];
          return Material(
            color: sky,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CardDetail(collection, card.id, flowers: flowers),
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SizedBox.expand(
                      child: Image.file(
                        card.image,
                        cacheWidth: 480,
                        fit: BoxFit.cover,
                        errorBuilder: (_, e, t) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    child: InkWell(
                      onTap: () => _edit(context, card),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                card.editableTitle.isEmpty
                                    ? 'adicione um título'
                                    : card.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: forest,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.edit_outlined,
                              semanticLabel: 'Editar título',
                              size: 18,
                              color: forest,
                            ),
                            if (card.pending || card.titlePending) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.cloud_upload_outlined,
                                semanticLabel: 'Sincronização pendente',
                                size: 18,
                                color: forest,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if ((card.row['description'] as String).isNotEmpty)
                    Text(
                      card.row['description'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  Future<void> _edit(BuildContext context, Sighting card) async {
    var title = card.editableTitle;
    final result = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Editar título', style: greetingStyle),
        content: TextFormField(
          autofocus: true,
          initialValue: title,
          decoration: const InputDecoration(hintText: 'adicione um título'),
          onChanged: (value) => title = value,
          onFieldSubmitted: (value) => Navigator.pop(dialog, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, title),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    try {
      await collection.rename(card.id, result);
    } on FileSystemException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar o título no aparelho.'),
          ),
        );
      }
    }
  }
}
