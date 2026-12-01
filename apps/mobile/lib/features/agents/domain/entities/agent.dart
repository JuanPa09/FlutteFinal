import 'package:freezed_annotation/freezed_annotation.dart';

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
  }) = _AgentDetail;
}
