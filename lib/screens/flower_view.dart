import '../widgets/delete_button.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../services/collection.dart';

Future<Uint8List> cropPhoto(File file, Rect area) async {
  final codec = await ui.instantiateImageCodec(await file.readAsBytes());
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final source = Rect.fromLTRB(
        (area.left * image.width).floorToDouble(),
        (area.top * image.height).floorToDouble(),
        (area.right * image.width).ceilToDouble(),
        (area.bottom * image.height).ceilToDouble(),
      );
      final recorder = ui.PictureRecorder();
      Canvas(
        recorder,
      ).drawImageRect(image, source, Offset.zero & source.size, Paint());
      final picture = recorder.endRecording();
      try {
        final result = await picture.toImage(
          source.width.toInt(),
          source.height.toInt(),
        );
        try {
          final png = await result.toByteData(format: ui.ImageByteFormat.png);
          if (png == null) throw const FormatException();
          return png.buffer.asUint8List();
        } finally {
          result.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

class FlowerView extends StatefulWidget {
  const FlowerView({super.key, required this.photo, required this.album});
  final Sighting photo;
  final Collection album;
  @override
  State<FlowerView> createState() => _FlowerViewState();
}

class _FlowerViewState extends State<FlowerView> {
  bool editing = false, busy = false;
  Rect area = const Rect.fromLTRB(.1, .1, .9, .9);
  String? error;
  Future<void> save() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final bytes = await cropPhoto(widget.photo.image, area);
      if (!mounted) return;
      await widget.album.replaceFlower(widget.photo, bytes);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Não foi possível salvar o recorte.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: Colors.black,
    child: SafeArea(
      child: Column(
        children: [
          Row(
            children: [
              if (editing)
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                          editing = false;
                          error = null;
                        }),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              else
                const CloseButton(color: Colors.white),
              const Spacer(),
              if (!editing)
                DeleteButton(
                  collection: widget.album,
                  item: widget.photo,
                  flower: true,
                ),
              if (editing)
                FilledButton(
                  onPressed: busy ? null : save,
                  child: Text(busy ? 'Salvando…' : 'Salvar'),
                )
              else
                IconButton(
                  tooltip: 'Recortar',
                  color: Colors.white,
                  icon: const Icon(Icons.crop),
                  onPressed: () => setState(() => editing = true),
                ),
            ],
          ),
          Expanded(
            child: SizedBox.expand(
              child: editing
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: widget.photo.ratio,
                          child: LayoutBuilder(
                            builder: (context, size) {
                              final w = size.maxWidth, h = size.maxHeight;
                              final r = Rect.fromLTRB(
                                area.left * w,
                                area.top * h,
                                area.right * w,
                                area.bottom * h,
                              );
                              return Stack(
                                clipBehavior: Clip.none,
                                fit: StackFit.expand,
                                children: [
                                  Image.file(widget.photo.image),
                                  Positioned.fromRect(
                                    rect: r,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) {
                                        final x = (area.left + d.delta.dx / w)
                                            .clamp(0.0, 1 - area.width);
                                        final y = (area.top + d.delta.dy / h)
                                            .clamp(0.0, 1 - area.height);
                                        setState(
                                          () => area = Rect.fromLTWH(
                                            x,
                                            y,
                                            area.width,
                                            area.height,
                                          ),
                                        );
                                      },
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  for (final left in [true, false])
                                    for (final top in [true, false])
                                      Positioned(
                                        left: (left ? r.left : r.right) - 22,
                                        top: (top ? r.top : r.bottom) - 22,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onPanUpdate: (d) {
                                            final dx = d.delta.dx / w,
                                                dy = d.delta.dy / h;
                                            setState(
                                              () => area = Rect.fromLTRB(
                                                left
                                                    ? (area.left + dx).clamp(
                                                        0.0,
                                                        area.right - .05,
                                                      )
                                                    : area.left,
                                                top
                                                    ? (area.top + dy).clamp(
                                                        0.0,
                                                        area.bottom - .05,
                                                      )
                                                    : area.top,
                                                left
                                                    ? area.right
                                                    : (area.right + dx).clamp(
                                                        area.left + .05,
                                                        1.0,
                                                      ),
                                                top
                                                    ? area.bottom
                                                    : (area.bottom + dy).clamp(
                                                        area.top + .05,
                                                        1.0,
                                                      ),
                                              ),
                                            );
                                          },
                                          child: const SizedBox.square(
                                            dimension: 44,
                                            child: Center(
                                              child: CircleAvatar(
                                                radius: 9,
                                                backgroundColor: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    )
                  : InteractiveViewer(
                      child: Image.file(
                        widget.photo.image,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),
          ),
          if (editing)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                error ?? 'Arraste os cantos para recortar ou mova a seleção.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
    ),
  );
}
