import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/chat_data_providers.dart';
import '../../domain/usecases/chat_usecases.dart';

// El dominio no depende de Riverpod (CLAUDE.md §4): los providers viven aquí.

final listConversationsProvider = Provider(
  (ref) => ListConversations(ref.watch(chatRepositoryProvider)),
);
final getChatThreadProvider = Provider(
  (ref) => GetChatThread(ref.watch(chatRepositoryProvider)),
);
final sendChatMessageProvider = Provider(
  (ref) => SendChatMessage(ref.watch(chatRepositoryProvider)),
);
final resumeReplyProvider = Provider(
  (ref) => ResumeReply(ref.watch(chatRepositoryProvider)),
);
final stopReplyProvider = Provider(
  (ref) => StopReply(ref.watch(chatRepositoryProvider)),
);
final retryReplyProvider = Provider(
  (ref) => RetryReply(ref.watch(chatRepositoryProvider)),
);
final restartConversationProvider = Provider(
  (ref) => RestartConversation(ref.watch(chatRepositoryProvider)),
);
final sendTestMessageProvider = Provider(
  (ref) => SendTestMessage(ref.watch(chatRepositoryProvider)),
);
