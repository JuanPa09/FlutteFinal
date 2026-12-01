import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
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
