/// Archivo elegido en el teléfono, antes de subirlo (CA-11).
/// Solo datos: la lectura del archivo la hace la capa de datos.
class PickedFile {
  const PickedFile({
    required this.name,
    required this.path,
    required this.sizeBytes,
  });

  final String name;
  final String path;
  final int sizeBytes;
}
