import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../services/gallery.dart';
import '../theme/app_theme.dart';
import '../widgets/bouquet.dart';
import '../widgets/frame.dart';

const albumName = 'Meu álbum de flores';

class FlowerButton extends StatelessWidget {
  const FlowerButton({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: albumName,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0xfffdf6ec),
      minimumSize: const Size.square(50),
    ),
    onPressed: onPressed,
    icon: const Bouquet(),
  );
}

class FlowerAlbum extends StatefulWidget {
  const FlowerAlbum({
    super.key,
    required this.album,
    this.pick = pickGalleryPhoto,
  });
  final Collection album;
  final Future<Uint8List?> Function() pick;
  @override
  State<FlowerAlbum> createState() => _FlowerAlbumState();
}

class _FlowerAlbumState extends State<FlowerAlbum> {
  bool busy = false;
  Future<void> add() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final photo = await widget.pick();
      if (photo != null && mounted) await widget.album.addFlower(photo);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível adicionar a foto. Tente novamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Frame(
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        children: [
          Row(
            children: [
              const BackButton(color: forest),
              Expanded(
                child: Text(
                  albumName,
                  textAlign: TextAlign.center,
                  style: verseStyle.copyWith(fontSize: 24, color: forest),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListenableBuilder(
              listenable: widget.album,
              builder: (context, _) {
                final photos = widget.album.items;
                if (photos.isEmpty) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 48,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xcafffaf1),
                        borderRadius: BorderRadius.circular(42),
                        boxShadow: softShadow,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Bouquet(size: 86),
                          const SizedBox(height: 24),
                          Text(
                            widget.album.readError
                                ? 'Não foi possível abrir o álbum.'
                                : 'Guarde aqui as flores que encontrar pelo caminho.',
                            textAlign: TextAlign.center,
                            style: verseStyle.copyWith(
                              fontSize: 24,
                              color: forest,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return GridView.builder(
                  itemCount: photos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: .82,
                  ),
                  itemBuilder: (_, i) {
                    final photo = photos[i];
                    return Semantics(
                      button: true,
                      label: 'Abrir foto ${i + 1}',
                      child: GestureDetector(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (dialog) => Dialog.fullscreen(
                            backgroundColor: Colors.black,
                            child: SafeArea(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  InteractiveViewer(
                                    child: Image.file(
                                      photo.image,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const Align(
                                    alignment: Alignment.topRight,
                                    child: CloseButton(color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                photo.image,
                                fit: BoxFit.cover,
                                cacheWidth: 540,
                                errorBuilder: (_, e, t) =>
                                    const Icon(Icons.broken_image_outlined),
                              ),
                              if (photo.pending)
                                const Positioned(
                                  right: 10,
                                  bottom: 10,
                                  child: CircleAvatar(
                                    backgroundColor: sky,
                                    radius: 16,
                                    child: Icon(
                                      Icons.cloud_upload_outlined,
                                      color: forest,
                                      size: 18,
                                      semanticLabel: 'Sincronização pendente',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: forest,
              minimumSize: const Size.fromHeight(60),
            ),
            onPressed: busy ? null : add,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(
              busy ? 'Adicionando…' : 'Adicionar foto',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}
