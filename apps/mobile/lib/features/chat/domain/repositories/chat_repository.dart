import '../entities/chat_entities.dart';

/// El chat (spec 006). Lanza `Failure`. Los `Stream` emiten `ReplyEvent` y fallan con
/// `Failure` (p. ej. `NotFoundFailure` si el agente ya no está disponible, o
/// `RejectedFailure` con `REPLY_IN_PROGRESS` o `DAILY_LIMIT_REACHED`). Cancelar la
/// suscripción cierra la conexión, pero no detiene la respuesta (CA-8): para eso,
/// [stopReply].
abstract interface class ChatRepository {
  /// CA-18
  Future<List<ConversationSummary>> listConversations();

  /// CA-2, CA-17, CA-21, CA-22
  Future<ChatThread> getThread(String agentId, {String? before});

  /// CA-3 a CA-7
  Stream<ReplyEvent> sendMessage(
    String agentId, {
    required String clientMessageId,
    required String text,
  });

  /// CA-8
  Stream<ReplyEvent> resumeReply(String messageId);

  /// CA-5
  Future<ChatMessage> stopReply(String messageId);

  /// CA-7
  Stream<ReplyEvent> retryReply(String messageId);

  /// CA-20
  Future<void> restartConversation(String agentId);

  /// CA-25, CA-26: no se guarda; cancelar la suscripción la detiene.
  Stream<ReplyEvent> testChat(String agentId, List<ChatTurn> turns);
}
