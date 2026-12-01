import 'package:freezed_annotation/freezed_annotation.dart';

part 'source.freezed.dart';

enum SourceType { file, url }

/// RN-3.2: Pendiente → Procesando → Lista | Con error.
enum SourceStatus { pending, processing, ready, failed }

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

    /// Motivo si está Con error (plan 003 §6.5).
    String? failureCode,
  }) = _Source;

  const Source._();

  /// Nombre del archivo o la dirección (CA-19).
  String get label => (type == SourceType.file ? fileName : url) ?? '';

  /// Pendiente o procesando: la app sigue consultando (spec 003, CA-2).
  bool get isInProgress =>
      status == SourceStatus.pending || status == SourceStatus.processing;
}
