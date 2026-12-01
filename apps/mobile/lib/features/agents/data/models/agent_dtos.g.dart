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
    };

_AgentSummaryDto _$AgentSummaryDtoFromJson(Map<String, dynamic> json) =>
    _AgentSummaryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      sourceCount: (json['sourceCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$AgentSummaryDtoToJson(_AgentSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'sourceCount': instance.sourceCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'description': instance.description,
    };

_AgentDetailDto _$AgentDetailDtoFromJson(Map<String, dynamic> json) =>
    _AgentDetailDto(
      id: json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      sources: (json['sources'] as List<dynamic>)
          .map((e) => SourceDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      description: json['description'] as String?,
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
    };
