import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image_picker/image_picker.dart';

// Reexportar sem EXIF mantém as coordenadas da foto fora do Storage.
Future<Uint8List?> pickGalleryPhoto({double? side}) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: side,
    maxHeight: side,
    requestFullMetadata: false,
  );
  if (picked == null) return null;
  if (side == null) return picked.readAsBytes();
  final codec = await ui.instantiateImageCodec(await picked.readAsBytes());
  try {
    final frame = await codec.getNextFrame();
    try {
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FormatException();
      return data.buffer.asUint8List();
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
