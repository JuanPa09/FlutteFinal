import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/usecases/chat_usecases.dart';

/// Campo para escribir (spec 006, CA-5, CA-6). Mientras el agente responde, "Enviar" se
/// convierte en "Detener".
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    required this.onSend,
    required this.onStop,
    required this.isReplying,
    super.key,
  });

  final ValueChanged<String> onSend;
  final VoidCallback onStop;
  final bool isReplying;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSend =>
      !widget.isReplying && normalizeMessage(_controller.text) != null;

  void _send() {
    if (!_canSend) return;
    widget.onSend(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final length = _controller.text.length;
    final remaining = maxMessageLength - length;
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(maxMessageLength),
                ],
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Escribe tu mensaje',
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  // CA-6: cerca del límite, cuántos caracteres quedan.
                  counterText: length >= messageCounterFrom
                      ? 'Quedan $remaining caracteres'
                      : null,
                  counterStyle: remaining == 0
                      ? TextStyle(color: theme.colorScheme.error)
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 4),
            if (widget.isReplying)
              IconButton.filledTonal(
                tooltip: 'Detener',
                onPressed: widget.onStop,
                icon: const Icon(Icons.stop),
              )
            else
              IconButton.filled(
                tooltip: 'Enviar',
                onPressed: _canSend ? _send : null,
                icon: const Icon(Icons.send),
              ),
          ],
        ),
      ),
    );
  }
}
