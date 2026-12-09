// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SourceDto _$SourceDtoFromJson(Map<String, dynamic> json) => _SourceDto(
  id: json['id'] as String,
  type: json['type'] as String,
  status: json['status'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  fileName: json['fileName'] as String?,
  sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
  url: json['url'] as String?,
  failureCode: json['failureCode'] as String?,
);

Map<String, dynamic> _$SourceDtoToJson(_SourceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'fileName': instance.fileName,
      'sizeBytes': instance.sizeBytes,
      'url': instance.url,
      'failureCode': instance.failureCode,
    };

_AgentSummaryDto _$AgentSummaryDtoFromJson(Map<String, dynamic> json) =>
    _AgentSummaryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      sourceCount: (json['sourceCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      description: json['description'] as String?,
      effectiveType: json['effectiveType'] as String?,
      processing: json['processing'] as bool? ?? false,
      avatarVersion: json['avatarVersion'] as String?,
      attention:
          (json['attention'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AgentSummaryDtoToJson(_AgentSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'sourceCount': instance.sourceCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'description': instance.description,
      'effectiveType': instance.effectiveType,
      'processing': instance.processing,
      'avatarVersion': instance.avatarVersion,
      'attention': instance.attention,
    };

_AgentDetailDto _$AgentDetailDtoFromJson(
  Map<String, dynamic> json,
) => _AgentDetailDto(
  id: json['id'] as String,
  name: json['name'] as String,
  status: json['status'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  sources: (json['sources'] as List<dynamic>)
      .map((e) => SourceDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  description: json['description'] as String?,
  effectiveType: json['effectiveType'] as String?,
  processing: json['processing'] as bool? ?? false,
  analysis: json['analysis'] == null
      ? null
      : AnalysisDto.fromJson(json['analysis'] as Map<String, dynamic>),
  avatarVersion: json['avatarVersion'] as String?,
  attention:
      (json['attention'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  config: json['config'] == null
      ? null
      : AgentConfigDto.fromJson(json['config'] as Map<String, dynamic>),
  publication: json['publication'] == null
      ? null
      : PublicationDto.fromJson(json['publication'] as Map<String, dynamic>),
  undeliveredOrders: (json['undeliveredOrders'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$AgentDetailDtoToJson(_AgentDetailDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'sources': instance.sources,
      'description': instance.description,
      'effectiveType': instance.effectiveType,
      'processing': instance.processing,
      'analysis': instance.analysis,
      'avatarVersion': instance.avatarVersion,
      'attention': instance.attention,
      'config': instance.config,
      'publication': instance.publication,
      'undeliveredOrders': instance.undeliveredOrders,
    };

_CatalogItemDto _$CatalogItemDtoFromJson(Map<String, dynamic> json) =>
    _CatalogItemDto(
      key: json['key'] as String,
      name: json['name'] as String,
      price: json['price'] as String?,
      documentPrices:
          (json['documentPrices'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      corrected: json['corrected'] as bool? ?? false,
      withdrawn: json['withdrawn'] as bool? ?? false,
      review: json['review'] as String? ?? 'NONE',
      currency: json['currency'] as String?,
      description: json['description'] as String?,
      uses: json['uses'] as String?,
      precautions: json['precautions'] as String?,
    );

Map<String, dynamic> _$CatalogItemDtoToJson(_CatalogItemDto instance) =>
    <String, dynamic>{
      'key': instance.key,
      'name': instance.name,
      'price': instance.price,
      'documentPrices': instance.documentPrices,
      'corrected': instance.corrected,
      'withdrawn': instance.withdrawn,
      'review': instance.review,
      'currency': instance.currency,
      'description': instance.description,
      'uses': instance.uses,
      'precautions': instance.precautions,
    };

_CatalogReviewDto _$CatalogReviewDtoFromJson(Map<String, dynamic> json) =>
    _CatalogReviewDto(
      duplicates: (json['duplicates'] as num?)?.toInt() ?? 0,
      conflicts: (json['conflicts'] as num?)?.toInt() ?? 0,
      waiting: (json['waiting'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$CatalogReviewDtoToJson(_CatalogReviewDto instance) =>
    <String, dynamic>{
      'duplicates': instance.duplicates,
      'conflicts': instance.conflicts,
      'waiting': instance.waiting,
    };

_WaitingCorrectionDto _$WaitingCorrectionDtoFromJson(
  Map<String, dynamic> json,
) => _WaitingCorrectionDto(
  key: json['key'] as String,
  name: json['name'] as String,
  price: json['price'] as String?,
  withdrawn: json['withdrawn'] as bool? ?? false,
);

Map<String, dynamic> _$WaitingCorrectionDtoToJson(
  _WaitingCorrectionDto instance,
) => <String, dynamic>{
  'key': instance.key,
  'name': instance.name,
  'price': instance.price,
  'withdrawn': instance.withdrawn,
};

_CatalogSummaryDto _$CatalogSummaryDtoFromJson(Map<String, dynamic> json) =>
    _CatalogSummaryDto(
      offered: (json['offered'] as num?)?.toInt() ?? 0,
      duplicates: (json['duplicates'] as num?)?.toInt() ?? 0,
      conflicts: (json['conflicts'] as num?)?.toInt() ?? 0,
      waiting: (json['waiting'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$CatalogSummaryDtoToJson(_CatalogSummaryDto instance) =>
    <String, dynamic>{
      'offered': instance.offered,
      'duplicates': instance.duplicates,
      'conflicts': instance.conflicts,
      'waiting': instance.waiting,
    };

_McpServerDto _$McpServerDtoFromJson(Map<String, dynamic> json) =>
    _McpServerDto(
      url: json['url'] as String,
      description: json['description'] as String,
      allowed: json['allowed'] as bool,
      rejectionReason: json['rejectionReason'] as String?,
    );

Map<String, dynamic> _$McpServerDtoToJson(_McpServerDto instance) =>
    <String, dynamic>{
      'url': instance.url,
      'description': instance.description,
      'allowed': instance.allowed,
      'rejectionReason': instance.rejectionReason,
    };

_AnalysisDto _$AnalysisDtoFromJson(Map<String, dynamic> json) => _AnalysisDto(
  status: json['status'] as String,
  updating: json['updating'] as bool? ?? false,
  failureCode: json['failureCode'] as String?,
  summary: json['summary'] as String?,
  suggestedType: json['suggestedType'] as String?,
  effectiveType: json['effectiveType'] as String?,
  typeOverride: json['typeOverride'] as String?,
  typeReason: json['typeReason'] as String?,
  detectedCurrency: json['detectedCurrency'] as String?,
  currency: json['currency'] as String?,
  currencyRequired: json['currencyRequired'] as bool? ?? false,
  productCount: (json['productCount'] as num?)?.toInt() ?? 0,
  productsPreview:
      (json['productsPreview'] as List<dynamic>?)
          ?.map((e) => CatalogItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  catalogReview: json['catalogReview'] == null
      ? const CatalogReviewDto()
      : CatalogReviewDto.fromJson(
          json['catalogReview'] as Map<String, dynamic>,
        ),
  mcpServers:
      (json['mcpServers'] as List<dynamic>?)
          ?.map((e) => McpServerDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  analyzedAt: json['analyzedAt'] == null
      ? null
      : DateTime.parse(json['analyzedAt'] as String),
);

Map<String, dynamic> _$AnalysisDtoToJson(_AnalysisDto instance) =>
    <String, dynamic>{
      'status': instance.status,
      'updating': instance.updating,
      'failureCode': instance.failureCode,
      'summary': instance.summary,
      'suggestedType': instance.suggestedType,
      'effectiveType': instance.effectiveType,
      'typeOverride': instance.typeOverride,
      'typeReason': instance.typeReason,
      'detectedCurrency': instance.detectedCurrency,
      'currency': instance.currency,
      'currencyRequired': instance.currencyRequired,
      'productCount': instance.productCount,
      'productsPreview': instance.productsPreview,
      'catalogReview': instance.catalogReview,
      'mcpServers': instance.mcpServers,
      'analyzedAt': instance.analyzedAt?.toIso8601String(),
    };

_CatalogDto _$CatalogDtoFromJson(Map<String, dynamic> json) => _CatalogDto(
  currency: json['currency'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => CatalogItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  waiting:
      (json['waiting'] as List<dynamic>?)
          ?.map((e) => WaitingCorrectionDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  summary: json['summary'] == null
      ? const CatalogSummaryDto()
      : CatalogSummaryDto.fromJson(json['summary'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CatalogDtoToJson(_CatalogDto instance) =>
    <String, dynamic>{
      'currency': instance.currency,
      'items': instance.items,
      'waiting': instance.waiting,
      'summary': instance.summary,
    };

_AgentConfigDto _$AgentConfigDtoFromJson(Map<String, dynamic> json) =>
    _AgentConfigDto(
      defaultWelcomeMessage: json['defaultWelcomeMessage'] as String,
      tone: json['tone'] as String,
      welcomeMessage: json['welcomeMessage'] as String?,
      extraInstructions: json['extraInstructions'] as String?,
      suggestedQuestions:
          (json['suggestedQuestions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      fallbackContact: json['fallbackContact'] as String?,
    );

Map<String, dynamic> _$AgentConfigDtoToJson(_AgentConfigDto instance) =>
    <String, dynamic>{
      'defaultWelcomeMessage': instance.defaultWelcomeMessage,
      'tone': instance.tone,
      'welcomeMessage': instance.welcomeMessage,
      'extraInstructions': instance.extraInstructions,
      'suggestedQuestions': instance.suggestedQuestions,
      'fallbackContact': instance.fallbackContact,
    };

_RequirementDto _$RequirementDtoFromJson(Map<String, dynamic> json) =>
    _RequirementDto(
      key: json['key'] as String,
      met: json['met'] as bool,
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$RequirementDtoToJson(_RequirementDto instance) =>
    <String, dynamic>{
      'key': instance.key,
      'met': instance.met,
      'reason': instance.reason,
    };

_PublicationWarningsDto _$PublicationWarningsDtoFromJson(
  Map<String, dynamic> json,
) => _PublicationWarningsDto(
  failedSources: (json['failedSources'] as num?)?.toInt() ?? 0,
  catalogReview: (json['catalogReview'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PublicationWarningsDtoToJson(
  _PublicationWarningsDto instance,
) => <String, dynamic>{
  'failedSources': instance.failedSources,
  'catalogReview': instance.catalogReview,
};

_PublicationDto _$PublicationDtoFromJson(Map<String, dynamic> json) =>
    _PublicationDto(
      canPublish: json['canPublish'] as bool,
      requirements:
          (json['requirements'] as List<dynamic>?)
              ?.map((e) => RequirementDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      warnings: json['warnings'] == null
          ? const PublicationWarningsDto()
          : PublicationWarningsDto.fromJson(
              json['warnings'] as Map<String, dynamic>,
            ),
      publishedAt: json['publishedAt'] == null
          ? null
          : DateTime.parse(json['publishedAt'] as String),
      attention:
          (json['attention'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$PublicationDtoToJson(_PublicationDto instance) =>
    <String, dynamic>{
      'canPublish': instance.canPublish,
      'requirements': instance.requirements,
      'warnings': instance.warnings,
      'publishedAt': instance.publishedAt?.toIso8601String(),
      'attention': instance.attention,
    };
