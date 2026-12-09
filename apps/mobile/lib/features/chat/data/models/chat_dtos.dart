import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../orders/data/models/order_dtos.dart';
import '../../domain/entities/chat_entities.dart';

part 'chat_dtos.freezed.dart';
part 'chat_dtos.g.dart';

/// Formas JSON de `/chat/*` y `/agents/:id/test-chat` (plan 006 §4).

ChatRole _role(String value) =>
    value == 'user' ? ChatRole.user : ChatRole.assistant;

/// Un estado desconocido (de una versión nueva del servidor) se muestra como completo.
MessageStatus _status(String value) => switch (value) {
  'streaming' => MessageStatus.streaming,
  'stopped' => MessageStatus.stopped,
  'failed' => MessageStatus.failed,
  _ => MessageStatus.complete,
};

@freezed
abstract class ChatAgentDto with _$ChatAgentDto {
  const factory ChatAgentDto({
    required String id,
    required String name,
    required String welcomeMessage,
    @Default('') String businessName,
    @Default(false) bool takesOrders,
    @Default(false) bool available,
    @Default([]) List<String> suggestedQuestions,
    String? description,
    String? avatarVersion,
  }) = _ChatAgentDto;

  const ChatAgentDto._();

  factory ChatAgentDto.fromJson(Map<String, dynamic> json) =>
      _$ChatAgentDtoFromJson(json);

  ChatAgent toDomain() => ChatAgent(
    id: id,
    name: name,
    businessName: businessName,
    takesOrders: takesOrders,
    available: available,
    welcomeMessage: welcomeMessage,
    suggestedQuestions: suggestedQuestions,
    description: description,
    avatarVersion: avatarVersion,
  );
}

@freezed
abstract class FailureInfoDto with _$FailureInfoDto {
  const factory FailureInfoDto({
    required String code,
    required String message,
  }) = _FailureInfoDto;

  factory FailureInfoDto.fromJson(Map<String, dynamic> json) =>
      _$FailureInfoDtoFromJson(json);
}

@freezed
abstract class ChatMessageDto with _$ChatMessageDto {
  const factory ChatMessageDto({
    required String id,
    required String role,
    required String status,
    required DateTime createdAt,
    @Default('') String text,
    String? clientMessageId,
    FailureInfoDto? failure,
    OrderProposalDto? proposal,
  }) = _ChatMessageDto;

  const ChatMessageDto._();

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageDtoFromJson(json);

  ChatMessage toDomain() => ChatMessage(
    id: id,
    role: _role(role),
    text: text,
    status: _status(status),
    createdAt: createdAt.toLocal(),
    clientMessageId: clientMessageId,
    failureCode: failure?.code,
    failureMessage: failure?.message,
    proposal: proposal?.toDomain(),
  );
}

@freezed
abstract class ChatThreadDto with _$ChatThreadDto {
  const factory ChatThreadDto({
    required ChatAgentDto agent,
    @Default([]) List<ChatMessageDto> messages,
    String? olderCursor,
  }) = _ChatThreadDto;

  const ChatThreadDto._();

  factory ChatThreadDto.fromJson(Map<String, dynamic> json) =>
      _$ChatThreadDtoFromJson(json);

  ChatThread toDomain() => ChatThread(
    agent: agent.toDomain(),
    messages: [for (final m in messages) m.toDomain()],
    olderCursor: olderCursor,
  );
}

@freezed
abstract class SummaryAgentDto with _$SummaryAgentDto {
  const factory SummaryAgentDto({
    required String id,
    required String name,
    @Default('') String businessName,
    @Default(false) bool available,
    String? avatarVersion,
  }) = _SummaryAgentDto;

  factory SummaryAgentDto.fromJson(Map<String, dynamic> json) =>
      _$SummaryAgentDtoFromJson(json);
}

@freezed
abstract class LastMessageDto with _$LastMessageDto {
  const factory LastMessageDto({
    required String role,
    required String text,
    required DateTime createdAt,
  }) = _LastMessageDto;

  factory LastMessageDto.fromJson(Map<String, dynamic> json) =>
      _$LastMessageDtoFromJson(json);
}

@freezed
abstract class ConversationSummaryDto with _$ConversationSummaryDto {
  const factory ConversationSummaryDto({
    required SummaryAgentDto agent,
    LastMessageDto? lastMessage,
  }) = _ConversationSummaryDto;

  const ConversationSummaryDto._();

  factory ConversationSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$ConversationSummaryDtoFromJson(json);

  ConversationSummary toDomain() => ConversationSummary(
    agentId: agent.id,
    agentName: agent.name,
    businessName: agent.businessName,
    available: agent.available,
    avatarVersion: agent.avatarVersion,
    lastMessage: switch (lastMessage) {
      null => null,
      final last => LastMessage(
        role: _role(last.role),
        text: last.text,
        createdAt: last.createdAt.toLocal(),
      ),
    },
  );
}
