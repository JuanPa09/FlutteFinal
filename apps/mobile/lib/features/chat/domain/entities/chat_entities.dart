import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../orders/domain/entities/order_entities.dart';

part 'chat_entities.freezed.dart';

/// El agente en el chat (spec 006, CA-2). Solo lo público (CA-29). Si dejó de estar
/// Publicado, `available` es false y solo se conservan el nombre y el negocio (CA-22).
@freezed
abstract class ChatAgent with _$ChatAgent {
  const factory ChatAgent({
    required String id,
    required String name,
    required String businessName,
    required bool takesOrders,
    required bool available,

    /// RN-6.6: con la configuración vigente; no se guarda como mensaje.
    required String welcomeMessage,
    @Default([]) List<String> suggestedQuestions,
    String? description,
    String? avatarVersion,
  }) = _ChatAgent;
}

enum ChatRole { user, assistant }

enum MessageStatus {
  /// Solo en la app: enviándose (el servidor todavía no lo confirmó).
  sending,

  /// Solo en la app: no llegó al servidor; se reenvía con el mismo id (CA-7).
  notSent,

  /// La respuesta se está escribiendo (CA-4).
  streaming,
  complete,

  /// "Respuesta detenida" (CA-5).
  stopped,

  /// La respuesta falló; se puede reintentar (CA-7).
  failed,
}

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required ChatRole role,
    required String text,
    required MessageStatus status,
    required DateTime createdAt,

    /// Solo del consumidor: lo genera la app.
    String? clientMessageId,

    /// Solo en `failed`: el motivo que da el servidor.
    String? failureCode,
    String? failureMessage,

    /// Spec 007, CA-9: la respuesta en curso está consultando el catálogo.
    @Default(false) bool searchingCatalog,

    /// Spec 008, CA-2: la propuesta de pedido de esta respuesta.
    OrderProposal? proposal,
  }) = _ChatMessage;
}

/// Historial de una conversación (CA-17, CA-21): del más antiguo al más nuevo.
@freezed
abstract class ChatThread with _$ChatThread {
  const factory ChatThread({
    required ChatAgent agent,
    required List<ChatMessage> messages,

    /// Para cargar los anteriores; null si no hay más.
    String? olderCursor,
  }) = _ChatThread;
}

/// Una fila de "Conversaciones" (CA-18).
@freezed
abstract class ConversationSummary with _$ConversationSummary {
  const factory ConversationSummary({
    required String agentId,
    required String agentName,
    required String businessName,
    required bool available,
    String? avatarVersion,
    LastMessage? lastMessage,
  }) = _ConversationSummary;
}

@freezed
abstract class LastMessage with _$LastMessage {
  const factory LastMessage({
    required ChatRole role,
    required String text,
    required DateTime createdAt,
  }) = _LastMessage;
}

/// Un turno de la conversación de prueba del admin (CA-25), que guarda la app.
@freezed
abstract class ChatTurn with _$ChatTurn {
  const factory ChatTurn({required ChatRole role, required String text}) =
      _ChatTurn;
}

/// Lo que llega mientras se genera una respuesta (plan 006 §4.3).
sealed class ReplyEvent {
  const ReplyEvent();
}

/// El servidor guardó el mensaje del consumidor.
final class MessageSaved extends ReplyEvent {
  const MessageSaved(this.message);
  final ChatMessage message;
}

/// Empezó la respuesta (en `streaming`).
final class ReplyStarted extends ReplyEvent {
  const ReplyStarted(this.reply);
  final ChatMessage reply;
}

/// Al reanudar: todo lo escrito hasta ahora (CA-8).
final class ReplySnapshot extends ReplyEvent {
  const ReplySnapshot(this.text);
  final String text;
}

/// Spec 008, CA-2: el agente armó una propuesta de pedido.
final class ReplyProposal extends ReplyEvent {
  const ReplyProposal(this.proposal);
  final OrderProposal proposal;
}

/// Spec 007, CA-9: el agente consulta el catálogo (`searching`) o vuelve a escribir.
final class ReplyActivity extends ReplyEvent {
  const ReplyActivity({required this.searching});
  final bool searching;
}

final class ReplyDelta extends ReplyEvent {
  const ReplyDelta(this.text);
  final String text;
}

/// Terminó: `complete` o `stopped`.
final class ReplyDone extends ReplyEvent {
  const ReplyDone(this.reply);
  final ChatMessage reply;
}

/// Falló (la respuesta queda `failed`).
final class ReplyFailed extends ReplyEvent {
  const ReplyFailed({required this.code, required this.message, this.reply});
  final String code;
  final String message;
  final ChatMessage? reply;
}
