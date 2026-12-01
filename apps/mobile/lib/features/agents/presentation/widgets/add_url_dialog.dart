import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/validators/agent_validators.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';

/// Pide una URL y la agrega como fuente (CA-16 a CA-18).
/// Devuelve `true` si se agregó.
Future<bool> showAddUrlDialog(BuildContext context, String agentId) async {
  final added = await showDialog<bool>(
    context: context,
    builder: (_) => AddUrlDialog(agentId: agentId),
  );
  return added ?? false;
}

class AddUrlDialog extends ConsumerStatefulWidget {
  const AddUrlDialog({required this.agentId, super.key});

  final String agentId;

  @override
  ConsumerState<AddUrlDialog> createState() => _AddUrlDialogState();
}

class _AddUrlDialogState extends ConsumerState<AddUrlDialog> {
  final _formKey = GlobalKey<FormState>();
  final _url = TextEditingController();
  bool _saving = false;
  String? _serverError;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(agentDetailProvider(widget.agentId).notifier)
          .addUrl(_url.text);
      if (mounted) Navigator.of(context).pop(true);
    } on Failure catch (failure) {
      // El texto escrito se conserva para corregirlo (CA-23).
      if (mounted) {
        setState(() {
          _saving = false;
          _serverError = switch (failure) {
            ValidationFailure(:final fieldErrors) =>
              fieldErrors['url']?.firstOrNull ?? agentFailureMessage(failure),
            _ => agentFailureMessage(failure),
          };
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar URL'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Se usará solo esa página. Puedes agregar varias URLs al agente.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _url,
              enabled: !_saving,
              autofocus: true,
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              validator: AgentValidators.url,
              forceErrorText: _serverError,
              onChanged: (_) {
                if (_serverError != null) setState(() => _serverError = null);
              },
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'URL de la página',
                hintText: 'https://docs.ejemplo.com/guia',
                prefixIcon: Icon(Icons.link),
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Agregar'),
        ),
      ],
    );
  }
}
