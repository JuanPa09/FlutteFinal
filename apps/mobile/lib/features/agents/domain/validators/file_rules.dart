import '../entities/picked_file.dart';

/// Reglas de archivos aplicables en el teléfono, antes de subir (CA-12, CA-13).
/// La verificación del contenido real (CA-14) la hace el servidor.
abstract final class FileRules {
  static const maxBytes = 20 * 1024 * 1024;
  static const allowedExtensions = ['pdf', 'txt', 'md', 'markdown', 'csv'];

  static const unsupportedTypeMessage =
      'Formato no permitido. Usa PDF, TXT, Markdown o CSV';
  static const tooLargeMessage = 'El archivo supera el máximo de 20 MB';
  static const emptyMessage = 'El archivo está vacío';

  /// Motivo del rechazo, o `null` si el archivo puede subirse.
  static String? rejectionFor(PickedFile file) {
    final dot = file.name.lastIndexOf('.');
    final extension = dot <= 0
        ? ''
        : file.name.substring(dot + 1).toLowerCase();
    if (!allowedExtensions.contains(extension)) return unsupportedTypeMessage;
    if (file.sizeBytes > maxBytes) return tooLargeMessage;
    if (file.sizeBytes == 0) return emptyMessage;
    return null;
  }
}
