import 'package:flutter/material.dart';

/// Pantalla de inicio del chat (spec 004, CA-11; la usa la 006): imagen, nombre,
/// mensaje de bienvenida y preguntas sugeridas.
class ChatWelcomeView extends StatelessWidget {
  const ChatWelcomeView({
    required this.avatar,
    required this.name,
    required this.welcomeMessage,
    this.suggestedQuestions = const [],
    this.onQuestionSelected,
    this.details,
    super.key,
  });

  /// Normalmente un `AgentAvatar` de 88 px.
  final Widget avatar;
  final String name;
  final String welcomeMessage;
  final List<String> suggestedQuestions;

  /// null = las preguntas se ven pero no se pueden enviar (vista previa, CA-12).
  final ValueChanged<String>? onQuestionSelected;

  /// Spec 005: información bajo el nombre (negocio, "Toma pedidos", descripción).
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          avatar,
          const SizedBox(height: 12),
          Text(
            name,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          if (details case final details?) ...[
            const SizedBox(height: 8),
            details,
          ],
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Text(welcomeMessage, style: theme.textTheme.bodyLarge),
            ),
          ),
          if (suggestedQuestions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final question in suggestedQuestions)
                  ActionChip(
                    label: Text(question),
                    onPressed: switch (onQuestionSelected) {
                      null => null,
                      final onSelected => () => onSelected(question),
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
