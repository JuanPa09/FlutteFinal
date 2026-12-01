import 'package:freezed_annotation/freezed_annotation.dart';

part 'source.freezed.dart';

enum SourceType { file, url }

/// La spec 003 agrega procesando, lista y con error.
enum SourceStatus { pending }

/// Documentación de un agente: un archivo subido o una URL (spec 002).
@freezed
abstract class Source with _$Source {
  const factory Source({
    required String id,
    required SourceType type,
    required SourceStatus status,
    required DateTime createdAt,
    String? fileName,
    int? sizeBytes,
    String? url,
  }) = _Source;

  const Source._();

  /// Nombre del archivo o la dirección (CA-19).
  String get label => (type == SourceType.file ? fileName : url) ?? '';
}
