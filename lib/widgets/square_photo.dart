import 'package:flutter/gestures.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class SquarePhoto extends FramedPhoto {
  const SquarePhoto(super.file, {super.key, super.radius});
}

class FramedPhoto extends StatefulWidget {
  const FramedPhoto(this.file, {this.aspect = 1, super.key, this.radius = 26})
    : provider = null;
  const FramedPhoto.fromProvider(
    ImageProvider source, {
    super.key,
    required this.aspect,
    required this.radius,
  }) : provider = source,
       file = null;
  final File? file;
  final ImageProvider? provider;
  final double radius, aspect;
  @override
  State<FramedPhoto> createState() => _SquarePhotoState();
}

class _SquarePhotoState extends State<FramedPhoto> {
  ImageInfo? frame;
  bool failed = false;
  late final stream = (widget.provider ?? FileImage(widget.file!)).resolve(
    ImageConfiguration.empty,
  );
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
      aspectRatio: widget.aspect,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: failed
            ? const Icon(Icons.broken_image_outlined)
            : image == null
            ? const ColoredBox(color: Color(0xffe5eadb))
            : LayoutBuilder(
                builder: (context, box) => PhotoViewport(
                  key: ValueKey(box.biggest),
                  side: box.maxWidth,
                  viewportHeight: box.maxHeight,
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
    this.viewportHeight,
    required this.ratio,
    required this.photo,
  });
  final double side, ratio;
  final double? viewportHeight;
  final Widget photo;
  @override
  State<PhotoViewport> createState() => _PhotoViewportState();
}

class _PhotoViewportState extends State<PhotoViewport> {
  // O lado menor ocupa o visor. O excedente permanece disponível para arrastar.
  late final viewportHeight = widget.viewportHeight ?? widget.side;
  late final width = math.max(widget.side, viewportHeight * widget.ratio);
  late final height = math.max(viewportHeight, widget.side / widget.ratio);
  late final controller = TransformationController(
    Matrix4.translationValues(
      (widget.side - width) / 2,
      (viewportHeight - height) / 2,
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
