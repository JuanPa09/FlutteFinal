import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/chat_entities.dart';
import '../providers/chat_usecase_providers.dart';

/// "Conversaciones" (spec 006, CA-18, CA-19). Se invalida cuando cambia una conversación.
final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationSummary>>(
      (ref) => ref.read(listConversationsProvider)(),
      retry: noRetry,
    );
