import 'package:flutter/material.dart';

import '../../domain/entities/agent_config.dart';
import '../../domain/validators/agent_config_validators.dart';

/// CA-5: agregar, editar, quitar y reordenar hasta 4 preguntas sugeridas.
class SuggestedQuestionsEditor extends StatelessWidget {
  const SuggestedQuestionsEditor({
    required this.questions,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  final List<String> questions;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  /// Error del servidor para el campo `suggestedQuestions`.
  final String? errorText;

  bool get _full => questions.length >= AgentConfigLimits.suggestedQuestions;

  Future<void> _add(BuildContext context) async {
    final question = await showQuestionDialog(context, others: questions);
    if (question != null) onChanged([...questions, question]);
  }

  Future<void> _edit(BuildContext context, int index) async {
    final question = await showQuestionDialog(
      context,
      initial: questions[index],
      others: [
        for (var i = 0; i < questions.length; i++)
          if (i != index) questions[i],
      ],
    );
    if (question != null) {
      onChanged([...questions]..[index] = question);
    }
  }

  void _remove(int index) => onChanged([...questions]..removeAt(index));

  void _reorder(int oldIndex, int newIndex) {
    final list = [...questions];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
    onChanged(list);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Preguntas sugeridas', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Ayudan a los clientes a saber qué pueden preguntar. Hasta '
          '${AgentConfigLimits.suggestedQuestions}; arrastra una para cambiar '
          'el orden.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (questions.isNotEmpty)
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: enabled,
            onReorder: enabled ? _reorder : (_, _) {},
            children: [
              for (final (index, question) in questions.indexed)
                ListTile(
                  key: ValueKey(question),
                  contentPadding: EdgeInsets.zero,
                  leading: ReorderableDragStartListener(
                    index: index,
                    enabled: enabled,
                    child: const Tooltip(
                      message: 'Arrastra para cambiar el orden',
                      child: Icon(Icons.drag_indicator),
                    ),
                  ),
                  title: Text(question),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar pregunta',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: enabled ? () => _edit(context, index) : null,
                      ),
                      IconButton(
                        tooltip: 'Quitar pregunta',
                        icon: const Icon(Icons.close),
                        onPressed: enabled ? () => _remove(index) : null,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        if (errorText case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: enabled && !_full ? () => _add(context) : null,
            icon: const Icon(Icons.add),
            label: Text(
              _full
                  ? 'Ya tienes ${AgentConfigLimits.suggestedQuestions} preguntas'
                  : 'Agregar pregunta',
            ),
          ),
        ),
      ],
    );
  }
}

/// Diálogo para escribir una pregunta. Devuelve el texto recortado, o null si se cancela.
Future<String?> showQuestionDialog(
  BuildContext context, {
  required List<String> others,
  String? initial,
}) => showDialog<String>(
  context: context,
  builder: (_) => _QuestionDialog(initial: initial, others: others),
);

class _QuestionDialog extends StatefulWidget {
  const _QuestionDialog({required this.others, this.initial});

  final String? initial;
  final List<String> others;

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? _validate(String? value) =>
      AgentConfigValidators.question(value) ??
      (AgentConfigValidators.isRepeated(value ?? '', widget.others)
          ? 'Ya agregaste esa pregunta'
          : null);

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_text.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'Nueva pregunta' : 'Editar pregunta'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _text,
        autofocus: true,
        maxLength: AgentConfigLimits.questionLength,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _submit(),
        validator: _validate,
        decoration: const InputDecoration(
          labelText: 'Pregunta',
          hintText: 'Ej.: ¿Hacen envíos?',
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Listo')),
    ],
  );
}
