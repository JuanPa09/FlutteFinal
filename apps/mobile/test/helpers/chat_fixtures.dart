import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/domain/repositories/chat_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

ChatAgent chatAgent({
  String id = 'a1',
  String name = 'Jabones Sofía',
  bool available = true,
  List<String> questions = const ['¿Hacen envíos?'],
}) => ChatAgent(
  id: id,
  name: name,
  businessName: 'Tienda Natural',
  takesOrders: true,
  available: available,
  welcomeMessage: '¡Hola! Soy $name. ¿En qué te puedo ayudar?',
  suggestedQuestions: questions,
  description: 'Jabones artesanales',
);

ChatMessage chatMessage(
  String id, {
  ChatRole role = ChatRole.assistant,
  String text = 'Hola',
  MessageStatus status = MessageStatus.complete,
  String? clientMessageId,
  String? failureCode,
  String? failureMessage,
}) => ChatMessage(
  id: id,
  role: role,
  text: text,
  status: status,
  createdAt: DateTime(2026, 12, 7, 10),
  clientMessageId: clientMessageId,
  failureCode: failureCode,
  failureMessage: failureMessage,
);

ChatMessage userMessage(String id, String text) =>
    chatMessage(id, role: ChatRole.user, text: text, clientMessageId: 'c-$id');

ChatThread chatThread({
  ChatAgent? agent,
  List<ChatMessage> messages = const [],
  String? olderCursor,
}) => ChatThread(
  agent: agent ?? chatAgent(),
  messages: messages,
  olderCursor: olderCursor,
);

void registerChatFallbacks() {
  registerFallbackValue(<ChatTurn>[]);
}

/// Sin conversaciones; cualquier chat → no disponible (spec 006).
MockChatRepository emptyChatRepository() {
  registerChatFallbacks();
  final repository = MockChatRepository();
  when(repository.listConversations).thenAnswer((_) async => []);
  when(
    () => repository.getThread(any(), before: any(named: 'before')),
  ).thenAnswer((_) async => throw const Failure.notFound());
  return repository;
}

/// Los eventos de una respuesta completa del modelo falso.
List<ReplyEvent> replyEvents({
  required ChatMessage user,
  String replyId = 'r1',
  List<String> deltas = const ['Ho', 'la'],
}) => [
  MessageSaved(user),
  ReplyStarted(chatMessage(replyId, text: '', status: MessageStatus.streaming)),
  for (final d in deltas) ReplyDelta(d),
  ReplyDone(chatMessage(replyId, text: deltas.join())),
];
