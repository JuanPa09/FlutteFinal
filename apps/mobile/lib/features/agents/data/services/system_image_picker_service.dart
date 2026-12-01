import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/picked_image.dart';
import '../../domain/repositories/image_picker_service.dart';

/// Galería del sistema + recorte nativo (uCrop en Android, TOCropViewController en iOS).
///
/// Reducir y recortar aquí es una comodidad: se sube menos y el admin elige el encuadre.
/// La seguridad no depende de la app: el servidor re-codifica todo (ADR-0007).
class SystemImagePickerService implements ImagePickerService {
  SystemImagePickerService({ImagePicker? picker, ImageCropper? cropper})
    : _picker = picker ?? ImagePicker(),
      _cropper = cropper ?? ImageCropper();

  final ImagePicker _picker;
  final ImageCropper _cropper;

  static const _title = 'Recortar imagen';

  @override
  Future<PickedImage?> pickSquareImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 90,
        // No hace falta la ubicación ni otros metadatos (y en iOS evita pedir más permisos).
        requestFullMetadata: false,
      );
      if (image == null) return null;

      final cropped = await _cropper.cropImage(
        sourcePath: image.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 1024,
        maxHeight: 1024,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: _title,
            lockAspectRatio: true,
            initAspectRatio: CropAspectRatioPreset.square,
            aspectRatioPresets: [CropAspectRatioPreset.square],
          ),
          IOSUiSettings(
            title: _title,
            doneButtonTitle: 'Listo',
            cancelButtonTitle: 'Cancelar',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
            aspectRatioPresets: [CropAspectRatioPreset.square],
          ),
        ],
      );
      if (cropped == null) return null;
      return PickedImage(
        bytes: await cropped.readAsBytes(),
        fileName: 'imagen-agente.jpg',
      );
    } on PlatformException {
      // Sin permiso para ver las fotos o el recorte no pudo abrirse.
      throw const Failure.rejected(code: 'IMAGE_PICKER_UNAVAILABLE');
    }
  }
}
