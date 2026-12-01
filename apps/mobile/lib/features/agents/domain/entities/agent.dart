import 'package:freezed_annotation/freezed_annotation.dart';

import 'agent_analysis.dart';
import 'source.dart';

part 'agent.freezed.dart';

/// RN-2.2: todo agente nace en borrador; la publicación llega en la spec 004.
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
  }) = _AgentSummary;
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
  }) = _AgentDetail;

  const AgentDetail._();

  /// CA-2: hay algo que todavía puede cambiar sin que el admin haga nada.
  bool get needsPolling =>
      processing || analysis.isInProgress || sources.any((s) => s.isInProgress);
}
