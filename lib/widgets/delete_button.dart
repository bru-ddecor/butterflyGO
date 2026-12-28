import 'package:flutter/material.dart';
import '../services/collection.dart';

class DeleteButton extends StatefulWidget {
  const DeleteButton({
    super.key,
    required this.collection,
    required this.item,
    this.flower = false,
  });
  final Collection collection;
  final Sighting item;
  final bool flower;
  @override
  State<DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<DeleteButton> {
  bool busy = false;
  Future<void> confirm() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(
          widget.flower ? 'Apagar foto do álbum?' : 'Apagar card da coleção?',
        ),
        content: Text(
          widget.flower
              ? 'A foto será removida do álbum da sua conta. A original na galeria do celular será mantida.'
              : 'A foto, o título, a descrição e as anotações serão removidos da sua conta. Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialog).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    setState(() => busy = true);
    try {
      await widget.collection.remove(widget.item);
      if (navigator.mounted && route?.isCurrent == true) {
        navigator.pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => busy = false);
      await showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Não foi possível apagar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: busy ? null : confirm,
    tooltip: widget.flower ? 'Apagar foto' : 'Apagar card',
    color: widget.flower ? Colors.white : null,
    icon: const Icon(Icons.delete_outline),
  );
}
