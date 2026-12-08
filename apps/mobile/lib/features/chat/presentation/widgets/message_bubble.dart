import 'package:flutter/material.dart';

import '../../domain/entities/chat_entities.dart';
import '../chat_messages.dart';
import 'formatted_text.dart';

/// Un mensaje del chat (spec 006, CA-4, CA-5, CA-7, CA-9).
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    this.onRetry,
    this.onLinkTap,
    super.key,
  });

  final ChatMessage message;

  /// "Reintentar": reenvía un mensaje no enviado o vuelve a pedir una respuesta fallida.
  final VoidCallback? onRetry;
  final ValueChanged<Uri>? onLinkTap;

  bool get _isUser => message.role == ChatRole.user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = message.status;

    Widget indicator(IconData icon, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: colors.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );

    final Widget content = switch (status) {
      // Spec 007, CA-9: mientras consulta el catálogo, debajo de lo ya escrito.
      MessageStatus.streaming when message.searchingCatalog => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.text.isNotEmpty) ...[
            FormattedText(message.text, onLinkTap: onLinkTap),
            const SizedBox(height: 6),
          ],
          indicator(Icons.manage_search, catalogSearchLabel),
        ],
      ),
      MessageStatus.streaming when message.text.isEmpty => indicator(
        Icons.more_horiz,
        typingLabel,
      ),
      MessageStatus.failed => const SizedBox.shrink(),
      _ when _isUser => Text(
        message.text,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: colors.onPrimaryContainer,
        ),
      ),
      _ => FormattedText(message.text, onLinkTap: onLinkTap),
    };

    final hasBubble = status != MessageStatus.failed;
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.82,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _isUser ? colors.primaryContainer : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(_isUser ? 18 : 4),
          topRight: Radius.circular(_isUser ? 4 : 18),
          bottomLeft: const Radius.circular(18),
          bottomRight: const Radius.circular(18),
        ),
      ),
      child: content,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: _isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (hasBubble) bubble,
          if (status == MessageStatus.stopped)
            const _Caption(
              icon: Icons.stop_circle_outlined,
              text: stoppedLabel,
            ),
          if (status == MessageStatus.notSent)
            _Problem(
              text: switch (message.failureMessage) {
                null => notSentLabel,
                final reason => '$notSentLabel. $reason',
              },
              onRetry: onRetry,
            ),
          if (status == MessageStatus.failed)
            _Problem(
              text: message.failureMessage ?? replyFailedMessage,
              onRetry: onRetry,
            ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// CA-7: el motivo y "Reintentar".
class _Problem extends StatelessWidget {
  const _Problem({required this.text, required this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Icon(Icons.error_outline, size: 16, color: color),
            Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}
