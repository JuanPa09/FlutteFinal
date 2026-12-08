import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  Future<List<ConversationSummary>> listConversations() async => [
    for (final item in await _remote.listConversations()) item.toDomain(),
  ];

  @override
  Future<ChatThread> getThread(String agentId, {String? before}) async =>
      (await _remote.getThread(agentId, before: before)).toDomain();

  @override
  Stream<ReplyEvent> sendMessage(
    String agentId, {
    required String clientMessageId,
    required String text,
  }) => _remote.sendMessage(
    agentId,
    clientMessageId: clientMessageId,
    text: text,
  );

  @override
  Stream<ReplyEvent> resumeReply(String messageId) =>
      _remote.resumeReply(messageId);

  @override
  Future<ChatMessage> stopReply(String messageId) async =>
      (await _remote.stopReply(messageId)).toDomain();

  @override
  Stream<ReplyEvent> retryReply(String messageId) =>
      _remote.retryReply(messageId);

  @override
  Future<void> restartConversation(String agentId) =>
      _remote.restartConversation(agentId);

  @override
  Stream<ReplyEvent> testChat(String agentId, List<ChatTurn> turns) =>
      _remote.testChat(agentId, turns);
}
