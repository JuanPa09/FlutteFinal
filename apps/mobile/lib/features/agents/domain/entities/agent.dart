import 'package:freezed_annotation/freezed_annotation.dart';

import 'agent_analysis.dart';
import 'agent_config.dart';
import 'publication.dart';
import 'source.dart';

part 'agent.freezed.dart';

/// RN-2.2 y spec 004 RN-4.1: Borrador ⇄ Publicado.
enum AgentStatus { draft, published }

/// Fila de la lista "Mis agentes" (CA-1).
@freezed
abstract class AgentSummary with _$AgentSummary {
  const factory AgentSummary({
    required String id,
    required String name,
    required AgentStatus status,
    required int sourceCount,
    required DateTime updatedAt,
    String? description,

    /// Spec 003: tipo efectivo (null hasta el primer análisis).
    AgentType? effectiveType,

    /// Spec 003: fuentes o análisis en curso (la lista se consulta mientras sea true).
    @Default(false) bool processing,

    /// Spec 004: versión de la imagen; null = iniciales (CA-10).
    String? avatarVersion,

    /// Spec 004, RN-4.8: motivos de "Necesita atención".
    @Default([]) List<AttentionReason> attention,
  }) = _AgentSummary;

  const AgentSummary._();

  bool get needsAttention => attention.isNotEmpty;
}

/// Agente con sus fuentes (CA-19).
@freezed
abstract class AgentDetail with _$AgentDetail {
  const factory AgentDetail({
    required String id,
    required String name,
    required AgentStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
    required List<Source> sources,
    String? description,

    /// Spec 003
    AgentType? effectiveType,
    @Default(false) bool processing,
    @Default(AgentAnalysis.empty) AgentAnalysis analysis,

    /// Spec 004
    String? avatarVersion,
    @Default([]) List<AttentionReason> attention,
    @Default(AgentConfig.empty) AgentConfig config,
    @Default(Publication.empty) Publication publication,

    /// Spec 009 (CA-14): pedidos Pendientes, Confirmados o Enviados.
    @Default(0) int undeliveredOrders,
  }) = _AgentDetail;

  const AgentDetail._();

  /// CA-2: hay algo que todavía puede cambiar sin que el admin haga nada.
  bool get needsPolling =>
      processing || analysis.isInProgress || sources.any((s) => s.isInProgress);

  bool get isPublished => status == AgentStatus.published;

  bool get needsAttention => attention.isNotEmpty;

  /// CA-20: quitar esta fuente dejaría a un Publicado sin fuentes Listas.
  bool isLastReadySource(Source source) =>
      isPublished &&
      source.status == SourceStatus.ready &&
      sources.where((s) => s.status == SourceStatus.ready).length <= 1;
}
