import 'package:freezed_annotation/freezed_annotation.dart';

part 'publication.freezed.dart';

/// RN-4.4. `unknown` = un requisito nuevo del servidor que esta versión de la app no
/// conoce: se muestra con un texto genérico en lugar de fallar (plan 004 §7.1).
enum RequirementKey { description, knowledge, idle, currency, unknown }

enum RequirementReason {
  descriptionMissing,
  noReadySources,
  analysisFailed,
  analysisMissing,
  processing,
  currencyMissing,
  unknown,
}

/// RN-4.8: por qué un agente Publicado "Necesita atención".
enum AttentionReason {
  analysisFailed,
  noReadySources,
  currencyMissing,

  /// Spec 011 (RN-11.7): duplicados o precios en conflicto sin resolver.
  catalogReview,

  /// Spec 011: todos los productos están retirados.
  noProductsOffered,
  unknown,
}

@freezed
abstract class PublicationRequirement with _$PublicationRequirement {
  const factory PublicationRequirement({
    required RequirementKey key,
    required bool met,
    RequirementReason? reason,
  }) = _PublicationRequirement;
}

/// Lo que calcula el servidor sobre la publicación (plan 004 §4). La app solo lo muestra.
@freezed
abstract class Publication with _$Publication {
  const factory Publication({
    required bool canPublish,
    @Default([]) List<PublicationRequirement> requirements,

    /// CA-15: avisos que no bloquean.
    @Default(0) int failedSources,
    @Default(0) int pendingMcpServers,

    /// Spec 011 (P5): duplicados y conflictos del catálogo sin resolver; no bloquean.
    @Default(0) int catalogReview,

    /// CA-16: fecha de la última publicación (se conserva al despublicar).
    DateTime? publishedAt,
    @Default([]) List<AttentionReason> attention,
  }) = _Publication;

  const Publication._();

  /// Respuestas anteriores a la spec 004.
  static const empty = Publication(canPublish: false);

  List<PublicationRequirement> get missing =>
      requirements.where((r) => !r.met).toList();

  bool get hasWarnings =>
      failedSources > 0 || pendingMcpServers > 0 || catalogReview > 0;
}
