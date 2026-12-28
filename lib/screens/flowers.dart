import '../widgets/mosaic.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../services/gallery.dart';
import '../theme/app_theme.dart';
import '../widgets/album_flower.dart';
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
    icon: const AlbumFlower(),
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
                          const AlbumFlower(size: 86),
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
                return Mosaic(photos: photos, album: widget.album);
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
