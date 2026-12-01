import '../entities/picked_file.dart';

/// Selector de archivos del teléfono (CA-11). Lista vacía si el usuario cancela.
abstract interface class FilePickerService {
  Future<List<PickedFile>> pickFiles();
}
