// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatAgentDto _$ChatAgentDtoFromJson(Map<String, dynamic> json) =>
    _ChatAgentDto(
      id: json['id'] as String,
      name: json['name'] as String,
      welcomeMessage: json['welcomeMessage'] as String,
      businessName: json['businessName'] as String? ?? '',
      takesOrders: json['takesOrders'] as bool? ?? false,
      available: json['available'] as bool? ?? false,
      suggestedQuestions:
          (json['suggestedQuestions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      description: json['description'] as String?,
      avatarVersion: json['avatarVersion'] as String?,
    );

Map<String, dynamic> _$ChatAgentDtoToJson(_ChatAgentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'welcomeMessage': instance.welcomeMessage,
      'businessName': instance.businessName,
      'takesOrders': instance.takesOrders,
      'available': instance.available,
      'suggestedQuestions': instance.suggestedQuestions,
      'description': instance.description,
      'avatarVersion': instance.avatarVersion,
    };

_FailureInfoDto _$FailureInfoDtoFromJson(Map<String, dynamic> json) =>
    _FailureInfoDto(
      code: json['code'] as String,
      message: json['message'] as String,
    );

Map<String, dynamic> _$FailureInfoDtoToJson(_FailureInfoDto instance) =>
    <String, dynamic>{'code': instance.code, 'message': instance.message};

_ChatMessageDto _$ChatMessageDtoFromJson(Map<String, dynamic> json) =>
    _ChatMessageDto(
      id: json['id'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      text: json['text'] as String? ?? '',
      clientMessageId: json['clientMessageId'] as String?,
      failure: json['failure'] == null
          ? null
          : FailureInfoDto.fromJson(json['failure'] as Map<String, dynamic>),
      proposal: json['proposal'] == null
          ? null
          : OrderProposalDto.fromJson(json['proposal'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatMessageDtoToJson(_ChatMessageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': instance.role,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'text': instance.text,
      'clientMessageId': instance.clientMessageId,
      'failure': instance.failure,
      'proposal': instance.proposal,
    };

_ChatThreadDto _$ChatThreadDtoFromJson(Map<String, dynamic> json) =>
    _ChatThreadDto(
      agent: ChatAgentDto.fromJson(json['agent'] as Map<String, dynamic>),
      messages:
          (json['messages'] as List<dynamic>?)
              ?.map((e) => ChatMessageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      olderCursor: json['olderCursor'] as String?,
    );

Map<String, dynamic> _$ChatThreadDtoToJson(_ChatThreadDto instance) =>
    <String, dynamic>{
      'agent': instance.agent,
      'messages': instance.messages,
      'olderCursor': instance.olderCursor,
    };

_SummaryAgentDto _$SummaryAgentDtoFromJson(Map<String, dynamic> json) =>
    _SummaryAgentDto(
      id: json['id'] as String,
      name: json['name'] as String,
      businessName: json['businessName'] as String? ?? '',
      available: json['available'] as bool? ?? false,
      avatarVersion: json['avatarVersion'] as String?,
    );

Map<String, dynamic> _$SummaryAgentDtoToJson(_SummaryAgentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'businessName': instance.businessName,
      'available': instance.available,
      'avatarVersion': instance.avatarVersion,
    };

_LastMessageDto _$LastMessageDtoFromJson(Map<String, dynamic> json) =>
    _LastMessageDto(
      role: json['role'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$LastMessageDtoToJson(_LastMessageDto instance) =>
    <String, dynamic>{
      'role': instance.role,
      'text': instance.text,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_ConversationSummaryDto _$ConversationSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _ConversationSummaryDto(
  agent: SummaryAgentDto.fromJson(json['agent'] as Map<String, dynamic>),
  lastMessage: json['lastMessage'] == null
      ? null
      : LastMessageDto.fromJson(json['lastMessage'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ConversationSummaryDtoToJson(
  _ConversationSummaryDto instance,
) => <String, dynamic>{
  'agent': instance.agent,
  'lastMessage': instance.lastMessage,
};
