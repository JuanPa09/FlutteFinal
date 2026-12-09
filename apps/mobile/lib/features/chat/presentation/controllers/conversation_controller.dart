import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/no_retry.dart';
import '../../../../core/utils/uuid.dart';
import '../../../orders/domain/entities/order_entities.dart';
import '../../domain/entities/chat_entities.dart';
import '../chat_messages.dart';
import '../providers/chat_usecase_providers.dart';
import 'conversations_controller.dart';

part 'conversation_controller.freezed.dart';

/// Se perdió la conexión mientras llegaba la respuesta: el servidor la sigue escribiendo
/// (CA-8), así que "Reintentar" vuelve a engancharse en lugar de pedir otra.
const connectionLostCode = 'CONNECTION_LOST';
const connectionLostMessage =
    'Se perdió la conexión. La respuesta se sigue escribiendo.';

@freezed
abstract class ConversationState with _$ConversationState {
  const factory ConversationState({
    required ChatAgent agent,
    required List<ChatMessage> messages,
    String? olderCursor,
    @Default(false) bool loadingOlder,
  }) = _ConversationState;

  const ConversationState._();

  /// CA-5: mientras se envía o se escribe una respuesta no se puede enviar otro mensaje.
  bool get isReplying => messages.any(
    (m) =>
        m.status == MessageStatus.sending ||
        m.status == MessageStatus.streaming,
  );

  ChatMessage? get streamingReply => messages
      .where(
        (m) =>
            m.role == ChatRole.assistant && m.status == MessageStatus.streaming,
      )
      .lastOrNull;
}

/// La conversación con un agente (spec 006, CA-2 a CA-8, CA-17, CA-20 a CA-24).
final conversationProvider = AsyncNotifierProvider.autoDispose
    .family<ConversationController, ConversationState, String>(
      ConversationController.new,
      retry: noRetry,
    );

/// Envía con el mensaje a la vista al instante, arma la respuesta con los fragmentos y
/// la reemplaza por la versión guardada al terminar. Salir de la pantalla corta la
/// conexión pero no la respuesta (CA-8): al volver se reanuda.
class ConversationController extends AsyncNotifier<ConversationState> {
  ConversationController(this.agentId);

  final String agentId;
  StreamSubscription<ReplyEvent>? _subscription;

  /// La respuesta a la que pertenecen los fragmentos que llegan.
  String? _replyId;

  @override
  Future<ConversationState> build() async {
    ref.onDispose(() => _subscription?.cancel());
    final thread = await ref.read(getChatThreadProvider)(agentId);
    final initial = ConversationState(
      agent: thread.agent,
      messages: thread.messages,
      olderCursor: thread.olderCursor,
    );
    // CA-8: si una respuesta quedó a medias, se engancha a ella.
    if (initial.streamingReply case final reply?) {
      unawaited(Future.microtask(() => _resume(reply.id)));
    }
    return initial;
  }

  ConversationState? get _current => state.value;

  void _update(ConversationState Function(ConversationState) change) {
    final current = _current;
    if (current != null && ref.mounted) state = AsyncData(change(current));
  }

  /// CA-3, CA-4
  void send(String text) {
    final current = _current;
    if (current == null || current.isReplying || !current.agent.available) {
      return;
    }
    final clientId = newUuidV4();
    final local = ChatMessage(
      id: 'local-$clientId',
      role: ChatRole.user,
      text: text.trim(),
      status: MessageStatus.sending,
      clientMessageId: clientId,
      createdAt: DateTime.now(),
    );
    _update((s) => s.copyWith(messages: [...s.messages, local]));
    _sendLocal(local);
  }

  /// CA-5: guarda lo escrito como "Respuesta detenida".
  Future<void> stop() async {
    final reply = _current?.streamingReply;
    if (reply == null) return;
    final stopped = await ref.read(stopReplyProvider)(reply.id);
    _upsert(stopped);
  }

  /// CA-7: reenvía un mensaje no enviado (mismo id) o vuelve a pedir una respuesta.
  void retry(ChatMessage message) {
    if (_current?.isReplying ?? true) return;
    if (message.role == ChatRole.user) {
      final again = message.copyWith(
        status: MessageStatus.sending,
        failureMessage: null,
      );
      _upsert(again);
      _sendLocal(again);
    } else if (message.failureCode == connectionLostCode) {
      _upsert(_streaming(message));
      _resume(message.id);
    } else {
      _upsert(_streaming(message));
      _replyId = message.id;
      _listen(ref.read(retryReplyProvider)(message.id));
    }
  }

  /// CA-8: al volver la app a primer plano, se reengancha a una respuesta a medias que
  /// nadie escucha (también si la conexión se cortó mientras estaba en segundo plano).
  void resumeIfNeeded() {
    if (_subscription != null) return;
    final reply = _current?.messages
        .where(
          (m) =>
              m.role == ChatRole.assistant &&
              (m.status == MessageStatus.streaming ||
                  m.failureCode == connectionLostCode),
        )
        .lastOrNull;
    if (reply == null) return;
    _upsert(_streaming(reply));
    _resume(reply.id);
  }

  /// CA-21
  Future<void> loadOlder() async {
    final current = _current;
    if (current == null ||
        current.olderCursor == null ||
        current.loadingOlder) {
      return;
    }
    _update((s) => s.copyWith(loadingOlder: true));
    try {
      final page = await ref.read(getChatThreadProvider)(
        agentId,
        before: current.olderCursor,
      );
      _update(
        (s) => s.copyWith(
          messages: [...page.messages, ...s.messages],
          olderCursor: page.olderCursor,
          loadingOlder: false,
        ),
      );
    } on Failure {
      _update((s) => s.copyWith(loadingOlder: false));
      rethrow;
    }
  }

  /// CA-20: borra la conversación y vuelve a la pantalla de inicio.
  Future<void> restart() async {
    await _subscription?.cancel();
    _subscription = null;
    await ref.read(restartConversationProvider)(agentId);
    _update((s) => s.copyWith(messages: const [], olderCursor: null));
    ref.invalidate(conversationsProvider);
  }

  void _sendLocal(ChatMessage local) {
    _replyId = null;
    _listen(
      ref.read(sendChatMessageProvider)(
        agentId,
        clientMessageId: local.clientMessageId!,
        text: local.text,
      ),
      pending: local,
    );
  }

  void _resume(String replyId) {
    if (!ref.mounted) return;
    _replyId = replyId;
    _listen(ref.read(resumeReplyProvider)(replyId));
  }

  void _listen(Stream<ReplyEvent> events, {ChatMessage? pending}) {
    unawaited(_subscription?.cancel());
    var saved = pending == null;
    // Se guarda en _subscription y se cancela al salir (ref.onDispose) o al reemplazarla.
    // ignore: cancel_subscriptions
    late final StreamSubscription<ReplyEvent> subscription;
    subscription = events.listen(
      (event) {
        if (event is MessageSaved) saved = true;
        _apply(event, pending);
      },
      onError: (Object error) => _onError(error, pending, saved: saved),
      onDone: () {
        if (_subscription == subscription) _subscription = null;
        ref.invalidate(conversationsProvider);
      },
      cancelOnError: true,
    );
    _subscription = subscription;
  }

  /// Spec 008: la propuesta cambió (confirmada, descartada o actualizada, CA-7 a CA-11).
  void replaceProposal(OrderProposal proposal) => _update(
    (s) => s.copyWith(
      messages: [
        for (final m in s.messages)
          if (m.proposal?.id == proposal.id)
            m.copyWith(proposal: proposal)
          else
            m,
      ],
    ),
  );

  void _apply(ReplyEvent event, ChatMessage? pending) {
    switch (event) {
      case MessageSaved(:final message):
        _update(
          (s) => s.copyWith(
            messages: [
              for (final m in s.messages)
                if (m.id == pending?.id) message else m,
            ],
          ),
        );
      case ReplyStarted(:final reply):
        _replyId = reply.id;
        _upsert(reply);
      case ReplySnapshot(:final text):
        _editReply((m) => m.copyWith(text: text));
      case ReplyDelta(:final text):
        _editReply(
          (m) => m.copyWith(text: m.text + text, searchingCatalog: false),
        );
      case ReplyActivity(:final searching):
        _editReply((m) => m.copyWith(searchingCatalog: searching));
      case ReplyProposal(:final proposal):
        _editReply((m) => m.copyWith(proposal: proposal));
      case ReplyDone(:final reply):
        _upsert(reply);
      case ReplyFailed(:final reply, :final code, :final message):
        if (reply != null) {
          _upsert(reply);
        } else {
          _editReply(
            (m) => m.copyWith(
              status: MessageStatus.failed,
              text: '',
              failureCode: code,
              failureMessage: message,
              searchingCatalog: false,
            ),
          );
        }
    }
  }

  void _onError(Object error, ChatMessage? pending, {required bool saved}) {
    _subscription = null;
    if (!saved && pending != null) {
      // No llegó al servidor (o lo rechazó): queda "No enviado" con el motivo (CA-7).
      if (error is NotFoundFailure) {
        // CA-23: el agente dejó de estar disponible.
        _update((s) => s.copyWith(agent: s.agent.copyWith(available: false)));
      }
      _upsert(
        pending.copyWith(
          status: MessageStatus.notSent,
          failureMessage: chatFailureMessage(error),
        ),
      );
      return;
    }
    // Se cortó a mitad: el servidor sigue con la respuesta (CA-8).
    _editReply(
      (m) => m.copyWith(
        status: MessageStatus.failed,
        failureCode: connectionLostCode,
        failureMessage: connectionLostMessage,
        searchingCatalog: false,
      ),
    );
  }

  void _editReply(ChatMessage Function(ChatMessage) change) {
    final id = _replyId;
    if (id == null) return;
    _update(
      (s) => s.copyWith(
        messages: [
          for (final m in s.messages)
            if (m.id == id) change(m) else m,
        ],
      ),
    );
  }

  /// Reemplaza el mensaje con el mismo id, o lo agrega al final.
  void _upsert(ChatMessage message) {
    _update((s) {
      final exists = s.messages.any((m) => m.id == message.id);
      return s.copyWith(
        messages: exists
            ? [
                for (final m in s.messages)
                  if (m.id == message.id) message else m,
              ]
            : [...s.messages, message],
      );
    });
  }

  static ChatMessage _streaming(ChatMessage message) => message.copyWith(
    status: MessageStatus.streaming,
    failureCode: null,
    failureMessage: null,
  );
}
