import 'dart:typed_data';

/// Foto elegida y recortada en el teléfono, lista para subir (spec 004, CA-8).
class PickedImage {
  const PickedImage({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}
