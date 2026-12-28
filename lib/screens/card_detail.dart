import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../widgets/delete_button.dart';
import '../theme/app_theme.dart';

class CardDetail extends StatelessWidget {
  const CardDetail(this.collection, this.id, {super.key});
  final Collection collection;
  final String id;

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
              decoration: const InputDecoration(labelText: 'Título'),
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
              SizedBox(
                height: MediaQuery.sizeOf(context).height * .5,
                child: InteractiveViewer(
                  child: Image.file(
                    item.image,
                    fit: BoxFit.contain,
                    errorBuilder: (_, e, t) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                item.editableTitle.isEmpty ? 'Sem título' : item.title,
                style: verseStyle.copyWith(color: forest),
              ),
              const SizedBox(height: 12),
              Text(
                description.isEmpty ? 'Sem descrição' : description,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.5,
                  color: forest,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
