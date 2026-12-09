import 'package:flutter/material.dart';

import '../../../orders/domain/entities/order_entities.dart';
import '../../domain/entities/chat_entities.dart';
import 'chat_composer.dart';
import 'message_bubble.dart';

/// El chat, compartido por el consumidor y la prueba del admin (plan 006 §7.1).
///
/// Sin mensajes muestra [emptyView] (la pantalla de inicio, CA-2); con mensajes, la
/// bienvenida como primer mensaje del agente y el historial, del más antiguo (arriba) al
/// más nuevo (abajo). Al subir hasta arriba carga los anteriores (CA-21).
class ChatView extends StatefulWidget {
  const ChatView({
    required this.messages,
    required this.welcomeMessage,
    required this.emptyView,
    required this.isReplying,
    required this.onSend,
    required this.onStop,
    required this.onRetry,
    this.onLinkTap,
    this.onLoadOlder,
    this.loadingOlder = false,
    this.blockedMessage,
    this.notice,
    this.proposalBuilder,
    super.key,
  });

  final List<ChatMessage> messages;
  final String welcomeMessage;
  final Widget emptyView;
  final bool isReplying;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;

  /// Reenviar un mensaje no enviado o reintentar una respuesta fallida (CA-7).
  final ValueChanged<ChatMessage> onRetry;
  final ValueChanged<Uri>? onLinkTap;

  /// null = no hay mensajes anteriores.
  final VoidCallback? onLoadOlder;
  final bool loadingOlder;

  /// Si no es null, reemplaza el campo para escribir (CA-22, CA-27).
  final String? blockedMessage;

  /// Aviso fijo arriba (p. ej. "Conversación de prueba: no se guarda").
  final Widget? notice;

  /// Spec 008, CA-2: la tarjeta de la propuesta de pedido, debajo de su respuesta.
  final Widget Function(OrderProposal proposal)? proposalBuilder;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadOlder);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadOlder() {
    // La lista está invertida: "arriba" es el final del scroll.
    if (widget.onLoadOlder != null &&
        !widget.loadingOlder &&
        _scroll.position.extentAfter < 200) {
      widget.onLoadOlder!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.messages;
    final colors = Theme.of(context).colorScheme;
    // Del más nuevo al más antiguo (lista invertida); la bienvenida va al final (arriba).
    final items = <Widget>[
      for (final m in messages.reversed)
        Column(
          key: ValueKey(m.id),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MessageBubble(
              message: m,
              onLinkTap: widget.onLinkTap,
              onRetry:
                  (m.status == MessageStatus.failed ||
                      m.status == MessageStatus.notSent)
                  ? () => widget.onRetry(m)
                  : null,
            ),
            if ((m.proposal, widget.proposalBuilder) case (
              final proposal?,
              final build?,
            ))
              Align(alignment: Alignment.centerLeft, child: build(proposal)),
          ],
        ),
      if (widget.onLoadOlder == null)
        MessageBubble(
          key: const ValueKey('welcome'),
          message: ChatMessage(
            id: 'welcome',
            role: ChatRole.assistant,
            text: widget.welcomeMessage,
            status: MessageStatus.complete,
            createdAt: DateTime.fromMillisecondsSinceEpoch(0),
          ),
          onLinkTap: widget.onLinkTap,
        ),
      if (widget.loadingOlder)
        const Padding(
          padding: EdgeInsets.all(12),
          child: Center(
            child: SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
    ];

    return Column(
      children: [
        if (widget.notice case final notice?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: notice,
          ),
        Expanded(
          child: messages.isEmpty
              ? widget.emptyView
              : ListView(
                  controller: _scroll,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  children: items,
                ),
        ),
        if (widget.blockedMessage case final blocked?)
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: colors.surfaceContainerHighest,
              child: Text(
                blocked,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          ChatComposer(
            onSend: widget.onSend,
            onStop: widget.onStop,
            isReplying: widget.isReplying,
          ),
      ],
    );
  }
}
