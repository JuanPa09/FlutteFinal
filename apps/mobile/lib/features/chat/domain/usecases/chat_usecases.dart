import '../../../../core/errors/failure.dart';
import '../entities/chat_entities.dart';
import '../repositories/chat_repository.dart';

// Casos de uso de la spec 006. Los que devuelven Future son `async` (lección de la 001).

/// RN-6.4, CA-6
const maxMessageLength = 2000;

/// CA-6: desde aquí se muestra cuántos caracteres quedan.
const messageCounterFrom = 1800;

/// CA-6: sin espacios alrededor; null si queda vacío o supera el máximo.
String? normalizeMessage(String raw) {
  final text = raw.trim();
  return text.isEmpty || text.length > maxMessageLength ? null : text;
}

Failure _invalidMessage() => const Failure.validation(
  fieldErrors: {
    'text': ['El mensaje debe tener entre 1 y 2.000 caracteres'],
  },
);

class ListConversations {
  const ListConversations(this._repository);
  final ChatRepository _repository;

  Future<List<ConversationSummary>> call() async =>
      _repository.listConversations();
}

class GetChatThread {
  const GetChatThread(this._repository);
  final ChatRepository _repository;

  Future<ChatThread> call(String agentId, {String? before}) async =>
      _repository.getThread(agentId, before: before);
}

class SendChatMessage {
  const SendChatMessage(this._repository);
  final ChatRepository _repository;

  Stream<ReplyEvent> call(
    String agentId, {
    required String clientMessageId,
    required String text,
  }) {
    final normalized = normalizeMessage(text);
    if (normalized == null) return Stream.error(_invalidMessage());
    return _repository.sendMessage(
      agentId,
      clientMessageId: clientMessageId,
      text: normalized,
    );
  }
}

class ResumeReply {
  const ResumeReply(this._repository);
  final ChatRepository _repository;

  Stream<ReplyEvent> call(String messageId) =>
      _repository.resumeReply(messageId);
}

class StopReply {
  const StopReply(this._repository);
  final ChatRepository _repository;

  Future<ChatMessage> call(String messageId) async =>
      _repository.stopReply(messageId);
}

class RetryReply {
  const RetryReply(this._repository);
  final ChatRepository _repository;

  Stream<ReplyEvent> call(String messageId) =>
      _repository.retryReply(messageId);
}

class RestartConversation {
  const RestartConversation(this._repository);
  final ChatRepository _repository;

  Future<void> call(String agentId) async =>
      _repository.restartConversation(agentId);
}

/// CA-25: el historial local, sin respuestas vacías (p. ej. detenidas antes de escribir).
class SendTestMessage {
  const SendTestMessage(this._repository);
  final ChatRepository _repository;

  Stream<ReplyEvent> call(String agentId, List<ChatTurn> history, String text) {
    final normalized = normalizeMessage(text);
    if (normalized == null) return Stream.error(_invalidMessage());
    return _repository.testChat(agentId, [
      for (final turn in history)
        if (turn.text.trim().isNotEmpty) turn,
      ChatTurn(role: ChatRole.user, text: normalized),
    ]);
  }
}
