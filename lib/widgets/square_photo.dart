import 'package:flutter/gestures.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class SquarePhoto extends StatefulWidget {
  const SquarePhoto(this.file, {super.key, this.radius = 26});
  final File file;
  final double radius;
  @override
  State<SquarePhoto> createState() => _SquarePhotoState();
}

class _SquarePhotoState extends State<SquarePhoto> {
  ImageInfo? frame;
  bool failed = false;
  late final stream = FileImage(widget.file).resolve(ImageConfiguration.empty);
  late final listener = ImageStreamListener(
    (next, synchronous) {
      final previous = frame;
      setState(() => frame = next);
      previous?.dispose();
    },
    onError: (Object error, StackTrace? stack) {
      setState(() => failed = true);
    },
  );

  @override
  void initState() {
    super.initState();
    stream.addListener(listener);
  }

  @override
  void dispose() {
    stream.removeListener(listener);
    frame?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = frame?.image;
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: failed
            ? const Icon(Icons.broken_image_outlined)
            : image == null
            ? const ColoredBox(color: Color(0xffe5eadb))
            : LayoutBuilder(
                builder: (context, box) => PhotoViewport(
                  key: ValueKey(box.maxWidth),
                  side: box.maxWidth,
                  ratio: image.width / image.height,
                  photo: RawImage(image: image, fit: BoxFit.contain),
                ),
              ),
      ),
    );
  }
}

class PhotoViewport extends StatefulWidget {
  const PhotoViewport({
    super.key,
    required this.side,
    required this.ratio,
    required this.photo,
  });
  final double side, ratio;
  final Widget photo;
  @override
  State<PhotoViewport> createState() => _PhotoViewportState();
}

class _PhotoViewportState extends State<PhotoViewport> {
  // O lado menor ocupa o visor. O excedente permanece disponível para arrastar.
  late final width = widget.side * math.max(1.0, widget.ratio);
  late final height = widget.side * math.max(1.0, 1 / widget.ratio);
  late final controller = TransformationController(
    Matrix4.translationValues(
      (widget.side - width) / 2,
      (widget.side - height) / 2,
      0,
    ),
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Foto do bichinho',
    hint: 'Arraste para enquadrar ou use dois dedos para ampliar.',
    // O arraste iniciado na foto deve enquadrá-la antes de a lista rolar.
    child: MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 2)),
      child: InteractiveViewer(
        constrained: false,
        transformationController: controller,
        maxScale: 4,
        child: SizedBox(width: width, height: height, child: widget.photo),
      ),
    ),
  );
}
