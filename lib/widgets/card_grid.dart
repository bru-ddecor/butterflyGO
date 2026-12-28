import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../theme/app_theme.dart';
import 'empty_collection.dart';

class CardGrid extends StatelessWidget {
  const CardGrid(this.collection, {super.key});
  final Collection collection;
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
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          card.title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: forest,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (card.pending)
                        const Icon(
                          Icons.cloud_upload_outlined,
                          semanticLabel: 'Sincronização pendente',
                          size: 18,
                          color: forest,
                        ),
                    ],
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
          );
        },
      );
    },
  );
}
