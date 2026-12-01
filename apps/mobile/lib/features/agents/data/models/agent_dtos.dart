import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../../domain/entities/agent_config.dart';
import '../../domain/entities/publication.dart';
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
    String? failureCode,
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
      'PROCESSING' => SourceStatus.processing,
      'READY' => SourceStatus.ready,
      'FAILED' => SourceStatus.failed,
      _ => throw FormatException('Estado de fuente desconocido: $status'),
    },
    createdAt: createdAt,
    fileName: fileName,
    sizeBytes: sizeBytes,
    url: url,
    failureCode: failureCode,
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
    String? effectiveType,
    @Default(false) bool processing,
    String? avatarVersion,
    @Default([]) List<String> attention,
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
    effectiveType: agentTypeFromApi(effectiveType),
    processing: processing,
    avatarVersion: avatarVersion,
    attention: attention.map(attentionReasonFromApi).toList(),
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
    String? effectiveType,
    @Default(false) bool processing,
    AnalysisDto? analysis,
    String? avatarVersion,
    @Default([]) List<String> attention,
    AgentConfigDto? config,
    PublicationDto? publication,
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
    effectiveType: agentTypeFromApi(effectiveType),
    processing: processing,
    analysis: analysis?.toDomain() ?? AgentAnalysis.empty,
    avatarVersion: avatarVersion,
    attention: attention.map(attentionReasonFromApi).toList(),
    config: config?.toDomain() ?? AgentConfig.empty,
    publication: publication?.toDomain() ?? Publication.empty,
  );
}

AgentStatus agentStatusFromApi(String value) => switch (value) {
  'DRAFT' => AgentStatus.draft,
  'PUBLISHED' => AgentStatus.published,
  _ => throw FormatException('Estado de agente desconocido: $value'),
};

// --- Spec 003 ---

@freezed
abstract class ProductDto with _$ProductDto {
  const factory ProductDto({
    required String id,
    required String name,
    required String price,
    String? currency,
    String? description,
    String? uses,
    String? precautions,
    @Default(false) bool possibleDuplicate,
  }) = _ProductDto;

  const ProductDto._();

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  Product toDomain() => Product(
    id: id,
    name: name,
    price: price,
    currency: currency,
    description: description,
    uses: uses,
    precautions: precautions,
    possibleDuplicate: possibleDuplicate,
  );
}

@freezed
abstract class McpServerDto with _$McpServerDto {
  const factory McpServerDto({
    required String url,
    required String description,
    required bool allowed,
    String? rejectionReason,
  }) = _McpServerDto;

  const McpServerDto._();

  factory McpServerDto.fromJson(Map<String, dynamic> json) =>
      _$McpServerDtoFromJson(json);

  McpServer toDomain() => McpServer(
    url: url,
    description: description,
    allowed: allowed,
    rejectionReason: rejectionReason,
  );
}

@freezed
abstract class AnalysisDto with _$AnalysisDto {
  const factory AnalysisDto({
    required String status,
    @Default(false) bool updating,
    String? failureCode,
    String? summary,
    String? suggestedType,
    String? effectiveType,
    String? typeOverride,
    String? typeReason,
    String? detectedCurrency,
    String? currency,
    @Default(false) bool currencyRequired,
    @Default(0) int productCount,
    @Default([]) List<ProductDto> productsPreview,
    @Default([]) List<McpServerDto> mcpServers,
    DateTime? analyzedAt,
  }) = _AnalysisDto;

  const AnalysisDto._();

  factory AnalysisDto.fromJson(Map<String, dynamic> json) =>
      _$AnalysisDtoFromJson(json);

  AgentAnalysis toDomain() => AgentAnalysis(
    status: switch (status) {
      'NONE' => AnalysisStatus.none,
      'PENDING' => AnalysisStatus.pending,
      'RUNNING' => AnalysisStatus.running,
      'READY' => AnalysisStatus.ready,
      'FAILED' => AnalysisStatus.failed,
      _ => throw FormatException('Estado de análisis desconocido: $status'),
    },
    updating: updating,
    failureCode: failureCode,
    summary: summary,
    suggestedType: agentTypeFromApi(suggestedType),
    effectiveType: agentTypeFromApi(effectiveType),
    typeOverride: agentTypeFromApi(typeOverride),
    typeReason: typeReason,
    detectedCurrency: detectedCurrency,
    currency: currency,
    currencyRequired: currencyRequired,
    productCount: productCount,
    productsPreview: productsPreview.map((p) => p.toDomain()).toList(),
    mcpServers: mcpServers.map((m) => m.toDomain()).toList(),
    analyzedAt: analyzedAt,
  );
}

@freezed
abstract class CatalogDto with _$CatalogDto {
  const factory CatalogDto({
    required List<ProductDto> products,
    String? currency,
  }) = _CatalogDto;

  const CatalogDto._();

  factory CatalogDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogDtoFromJson(json);

  Catalog toDomain() => Catalog(
    currency: currency,
    products: products.map((p) => p.toDomain()).toList(),
  );
}

AgentType? agentTypeFromApi(String? value) => switch (value) {
  null => null,
  'INFORMATIVE' => AgentType.informative,
  'SALES' => AgentType.sales,
  _ => throw FormatException('Tipo de agente desconocido: $value'),
};

// --- Spec 004 ---

@freezed
abstract class AgentConfigDto with _$AgentConfigDto {
  const factory AgentConfigDto({
    required String defaultWelcomeMessage,
    required String tone,
    String? welcomeMessage,
    String? extraInstructions,
    @Default([]) List<String> suggestedQuestions,
    String? fallbackContact,
  }) = _AgentConfigDto;

  const AgentConfigDto._();

  factory AgentConfigDto.fromJson(Map<String, dynamic> json) =>
      _$AgentConfigDtoFromJson(json);

  AgentConfig toDomain() => AgentConfig(
    defaultWelcomeMessage: defaultWelcomeMessage,
    welcomeMessage: welcomeMessage,
    tone: agentToneFromApi(tone),
    extraInstructions: extraInstructions,
    suggestedQuestions: suggestedQuestions,
    fallbackContact: fallbackContact,
  );
}

@freezed
abstract class RequirementDto with _$RequirementDto {
  const factory RequirementDto({
    required String key,
    required bool met,
    String? reason,
  }) = _RequirementDto;

  const RequirementDto._();

  factory RequirementDto.fromJson(Map<String, dynamic> json) =>
      _$RequirementDtoFromJson(json);

  PublicationRequirement toDomain() => PublicationRequirement(
    key: switch (key) {
      'DESCRIPTION' => RequirementKey.description,
      'KNOWLEDGE' => RequirementKey.knowledge,
      'IDLE' => RequirementKey.idle,
      'CURRENCY' => RequirementKey.currency,
      _ => RequirementKey.unknown,
    },
    met: met,
    reason: switch (reason) {
      null => null,
      'DESCRIPTION_MISSING' => RequirementReason.descriptionMissing,
      'NO_READY_SOURCES' => RequirementReason.noReadySources,
      'ANALYSIS_FAILED' => RequirementReason.analysisFailed,
      'ANALYSIS_MISSING' => RequirementReason.analysisMissing,
      'PROCESSING' => RequirementReason.processing,
      'CURRENCY_MISSING' => RequirementReason.currencyMissing,
      _ => RequirementReason.unknown,
    },
  );
}

@freezed
abstract class PublicationWarningsDto with _$PublicationWarningsDto {
  const factory PublicationWarningsDto({
    @Default(0) int failedSources,
    @Default(0) int pendingMcpServers,
  }) = _PublicationWarningsDto;

  factory PublicationWarningsDto.fromJson(Map<String, dynamic> json) =>
      _$PublicationWarningsDtoFromJson(json);
}

@freezed
abstract class PublicationDto with _$PublicationDto {
  const factory PublicationDto({
    required bool canPublish,
    @Default([]) List<RequirementDto> requirements,
    @Default(PublicationWarningsDto()) PublicationWarningsDto warnings,
    DateTime? publishedAt,
    @Default([]) List<String> attention,
  }) = _PublicationDto;

  const PublicationDto._();

  factory PublicationDto.fromJson(Map<String, dynamic> json) =>
      _$PublicationDtoFromJson(json);

  Publication toDomain() => Publication(
    canPublish: canPublish,
    requirements: requirements.map((r) => r.toDomain()).toList(),
    failedSources: warnings.failedSources,
    pendingMcpServers: warnings.pendingMcpServers,
    publishedAt: publishedAt,
    attention: attention.map(attentionReasonFromApi).toList(),
  );
}

/// Un tono desconocido es un error de contrato (como los estados de la 003).
AgentTone agentToneFromApi(String value) => switch (value) {
  'PROFESSIONAL' => AgentTone.professional,
  'FRIENDLY' => AgentTone.friendly,
  'CONCISE' => AgentTone.concise,
  _ => throw FormatException('Tono desconocido: $value'),
};

String agentToneToApi(AgentTone tone) => switch (tone) {
  AgentTone.professional => 'PROFESSIONAL',
  AgentTone.friendly => 'FRIENDLY',
  AgentTone.concise => 'CONCISE',
};

/// Un motivo nuevo del servidor se muestra con un texto genérico (plan 004 §7.1).
AttentionReason attentionReasonFromApi(String value) => switch (value) {
  'ANALYSIS_FAILED' => AttentionReason.analysisFailed,
  'NO_READY_SOURCES' => AttentionReason.noReadySources,
  'CURRENCY_MISSING' => AttentionReason.currencyMissing,
  _ => AttentionReason.unknown,
};

/// Cuerpo de `PUT /agents/:id/config` (plan 004 §5): siempre todos los campos.
Map<String, Object?> agentConfigToJson(AgentConfigInput config) => {
  'welcomeMessage': config.welcomeMessage,
  'tone': agentToneToApi(config.tone),
  'extraInstructions': config.extraInstructions,
  'suggestedQuestions': config.suggestedQuestions,
  'fallbackContact': config.fallbackContact,
};
