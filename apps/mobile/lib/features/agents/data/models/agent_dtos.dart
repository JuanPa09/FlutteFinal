import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/agent.dart';
import '../../domain/entities/source.dart';

part 'agent_dtos.freezed.dart';
part 'agent_dtos.g.dart';

/// Formas JSON de la API de agentes (plan 002 §4).

@freezed
abstract class SourceDto with _$SourceDto {
  const factory SourceDto({
    required String id,
    required String type,
    required String status,
    required DateTime createdAt,
    String? fileName,
    int? sizeBytes,
    String? url,
  }) = _SourceDto;

  const SourceDto._();

  factory SourceDto.fromJson(Map<String, dynamic> json) =>
      _$SourceDtoFromJson(json);

  Source toDomain() => Source(
    id: id,
    type: switch (type) {
      'FILE' => SourceType.file,
      'URL' => SourceType.url,
      _ => throw FormatException('Tipo de fuente desconocido: $type'),
    },
    status: switch (status) {
      'PENDING' => SourceStatus.pending,
      _ => throw FormatException('Estado de fuente desconocido: $status'),
    },
    createdAt: createdAt,
    fileName: fileName,
    sizeBytes: sizeBytes,
    url: url,
  );
}

@freezed
abstract class AgentSummaryDto with _$AgentSummaryDto {
  const factory AgentSummaryDto({
    required String id,
    required String name,
    required String status,
    required int sourceCount,
    required DateTime updatedAt,
    String? description,
  }) = _AgentSummaryDto;

  const AgentSummaryDto._();

  factory AgentSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$AgentSummaryDtoFromJson(json);

  AgentSummary toDomain() => AgentSummary(
    id: id,
    name: name,
    status: agentStatusFromApi(status),
    sourceCount: sourceCount,
    updatedAt: updatedAt,
    description: description,
  );
}

@freezed
abstract class AgentDetailDto with _$AgentDetailDto {
  const factory AgentDetailDto({
    required String id,
    required String name,
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
    required List<SourceDto> sources,
    String? description,
  }) = _AgentDetailDto;

  const AgentDetailDto._();

  factory AgentDetailDto.fromJson(Map<String, dynamic> json) =>
      _$AgentDetailDtoFromJson(json);

  AgentDetail toDomain() => AgentDetail(
    id: id,
    name: name,
    status: agentStatusFromApi(status),
    createdAt: createdAt,
    updatedAt: updatedAt,
    sources: sources.map((s) => s.toDomain()).toList(),
    description: description,
  );
}

AgentStatus agentStatusFromApi(String value) => switch (value) {
  'DRAFT' => AgentStatus.draft,
  'PUBLISHED' => AgentStatus.published,
  _ => throw FormatException('Estado de agente desconocido: $value'),
};
