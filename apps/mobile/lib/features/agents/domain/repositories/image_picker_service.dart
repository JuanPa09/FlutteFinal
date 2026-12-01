import '../entities/picked_image.dart';

/// Elegir una foto del teléfono y recortarla en cuadrado (spec 004, CA-8).
/// Devuelve null si el admin cancela en cualquiera de los dos pasos.
abstract interface class ImagePickerService {
  Future<PickedImage?> pickSquareImage();
}
