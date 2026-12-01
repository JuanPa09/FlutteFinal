import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../../domain/entities/picked_file.dart';
import '../../domain/repositories/file_picker_service.dart';

/// Usa el selector del sistema (app Archivos en iOS, selector de documentos en Android).
///
/// No filtra por extensión: así el admin ve todos sus archivos y, si elige uno no
/// permitido, recibe el motivo (CA-12) en lugar de no encontrarlo.
class SystemFilePickerService implements FilePickerService {
  @override
  Future<List<PickedFile>> pickFiles() async {
    final files = await FilePicker.pickFiles();
    return [for (final file in files) await _toPickedFile(file)];
  }

  Future<PickedFile> _toPickedFile(PlatformFile file) async {
    // En Android, un archivo de un proveedor de contenido (p. ej. Drive) no tiene
    // ruta local: se copia a un temporal para poder subirlo como multipart.
    var path = file.path;
    if (path == null) {
      final dir = await Directory.systemTemp.createTemp('docagents-pick-');
      final copy = File('${dir.path}/${file.name}');
      await copy.writeAsBytes(await file.readAsBytes());
      path = copy.path;
    }
    return PickedFile(
      name: file.name,
      path: path,
      sizeBytes: await file.length() ?? await File(path).length(),
    );
  }
}
