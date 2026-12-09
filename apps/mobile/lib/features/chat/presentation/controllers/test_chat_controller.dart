import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../orders/domain/entities/order_entities.dart';
import '../../domain/entities/chat_entities.dart';
import '../chat_messages.dart';
import '../providers/chat_usecase_providers.dart';

/// Conversación de prueba del admin (spec 006, CA-25, CA-26): vive solo en la app y se
/// pierde al salir de la vista previa. El historial se envía en cada mensaje.
final testChatProvider = NotifierProvider.autoDispose
    .family<TestChatController, List<ChatMessage>, String>(
      TestChatController.new,
    );

class TestChatController extends Notifier<List<ChatMessage>> {
  TestChatController(this.agentId);

  final String agentId;
  StreamSubscription<ReplyEvent>? _subscription;
  int _sequence = 0;

  @override
  List<ChatMessage> build() {
    ref.onDispose(() => _subscription?.cancel());
    return const [];
  }

  bool get isReplying => state.any(
    (m) =>
        m.status == MessageStatus.sending ||
        m.status == MessageStatus.streaming,
  );

  void send(String text) {
    if (isReplying) return;
    final user = _message(ChatRole.user, text.trim(), MessageStatus.sending);
    final history = _history(state);
    state = [...state, user];
    _request(history, user);
  }

  /// CA-26: como no se guarda, detener es cortar la conexión; queda lo escrito.
  Future<void> stop() async {
    final subscription = _subscription;
    _subscription = null;
    // Se marca al instante; cortar la conexión puede tardar un poco más.
    state = [
      for (final m in state)
        if (m.status == MessageStatus.streaming)
          m.copyWith(status: MessageStatus.stopped, searchingCatalog: false)
        else if (m.status == MessageStatus.sending)
          m.copyWith(status: MessageStatus.notSent, failureMessage: null)
        else
          m,
    ];
    await subscription?.cancel();
  }

  /// CA-7: reenvía el mensaje no enviado o vuelve a pedir la respuesta fallida.
  void retry(ChatMessage message) {
    if (isReplying) return;
    final index = state.indexWhere((m) => m.id == message.id);
    if (index < 0) return;
    // El mensaje del consumidor al que hay que responder.
    final userIndex = message.role == ChatRole.user ? index : index - 1;
    if (userIndex < 0 || state[userIndex].role != ChatRole.user) return;
    final user = state[userIndex].copyWith(
      status: MessageStatus.sending,
      failureMessage: null,
    );
    final before = state.sublist(0, userIndex);
    state = [...before, user];
    _request(_history(before), user);
  }

  /// CA-26: sin confirmación (no hay nada guardado).
  /// CA-21: en la prueba, descartar solo cambia la tarjeta (no hay nada guardado).
  void replaceProposal(OrderProposal proposal) => state = [
    for (final m in state)
      if (m.proposal?.id == proposal.id) m.copyWith(proposal: proposal) else m,
  ];

  void restart() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    state = const [];
  }

  void _request(List<ChatTurn> history, ChatMessage user) {
    final reply = _message(ChatRole.assistant, '', MessageStatus.streaming);
    var started = false;
    unawaited(_subscription?.cancel());
    _subscription = ref
        .read(sendTestMessageProvider)(agentId, history, user.text)
        .listen(
          (event) {
            if (!started) {
              started = true;
              state = [
                for (final m in state)
                  if (m.id == user.id)
                    m.copyWith(status: MessageStatus.complete)
                  else
                    m,
                reply,
              ];
            }
            _apply(event, reply.id);
          },
          onError: (Object error) {
            _subscription = null;
            state = started
                ? [
                    for (final m in state)
                      if (m.id == reply.id)
                        m.copyWith(
                          status: MessageStatus.failed,
                          text: '',
                          failureMessage: chatFailureMessage(error),
                        )
                      else
                        m,
                  ]
                : [
                    for (final m in state)
                      if (m.id == user.id)
                        m.copyWith(
                          status: MessageStatus.notSent,
                          failureMessage: chatFailureMessage(error),
                        )
                      else
                        m,
                  ];
          },
          onDone: () => _subscription = null,
          cancelOnError: true,
        );
  }

  void _apply(ReplyEvent event, String replyId) {
    ChatMessage change(ChatMessage m) => switch (event) {
      ReplyDelta(:final text) => m.copyWith(
        text: m.text + text,
        searchingCatalog: false,
      ),
      ReplyActivity(:final searching) => m.copyWith(
        searchingCatalog: searching,
      ),
      ReplyProposal(:final proposal) => m.copyWith(proposal: proposal),
      ReplySnapshot(:final text) => m.copyWith(text: text),
      ReplyDone(:final reply) => m.copyWith(
        text: reply.text,
        status: reply.status,
        searchingCatalog: false,
      ),
      ReplyFailed(:final message) => m.copyWith(
        status: MessageStatus.failed,
        text: '',
        failureMessage: message,
        searchingCatalog: false,
      ),
      _ => m,
    };
    state = [
      for (final m in state)
        if (m.id == replyId) change(m) else m,
    ];
  }

  /// Lo que se le manda al servidor: mensajes enviados y respuestas con texto.
  static List<ChatTurn> _history(List<ChatMessage> messages) => [
    for (final m in messages)
      if ((m.role == ChatRole.user && m.status == MessageStatus.complete) ||
          (m.role == ChatRole.assistant &&
              (m.status == MessageStatus.complete ||
                  m.status == MessageStatus.stopped)))
        ChatTurn(role: m.role, text: m.text),
  ];

  ChatMessage _message(ChatRole role, String text, MessageStatus status) =>
      ChatMessage(
        id: 'test-${_sequence++}',
        role: role,
        text: text,
        status: status,
        createdAt: DateTime.now(),
      );
}
