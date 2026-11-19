import 'package:flutter/material.dart';

enum MessageBannerKind { error, info }

/// Mensaje destacado dentro de un formulario (errores del servidor, sesión expirada).
class MessageBanner extends StatelessWidget {
  const MessageBanner({
    required this.message,
    this.kind = MessageBannerKind.error,
    super.key,
  });

  final String message;
  final MessageBannerKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isError = kind == MessageBannerKind.error;
    final background = isError
        ? colors.errorContainer
        : colors.secondaryContainer;
    final foreground = isError
        ? colors.onErrorContainer
        : colors.onSecondaryContainer;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.info_outline,
              color: foreground,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
          ],
        ),
      ),
    );
  }
}
