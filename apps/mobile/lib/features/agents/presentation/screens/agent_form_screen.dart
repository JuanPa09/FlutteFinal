import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/agent.dart';
import '../../domain/validators/agent_validators.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';
import '../controllers/agent_form_controller.dart';

/// Crear (CA-5, CA-6, CA-7, CA-10) o editar (CA-8) un agente.
class AgentFormScreen extends ConsumerWidget {
  const AgentFormScreen({this.agentId, super.key});

  /// `null` = crear; con valor = editar.
  final String? agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = agentId;
    if (id == null) return const _AgentForm();

    // Editar: se precarga con los datos actuales del agente.
    final agent = ref.watch(agentDetailProvider(id));
    return agent.when(
      skipLoadingOnReload: true,
      data: (agent) => _AgentForm(initial: agent),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Editar agente')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Editar agente')),
        body: ErrorView(
          error: error,
          describe: agentFailureMessage,
          onRetry: () => ref.invalidate(agentDetailProvider(id)),
        ),
      ),
    );
  }
}

class _AgentForm extends ConsumerStatefulWidget {
  const _AgentForm({this.initial});

  final AgentDetail? initial;

  @override
  ConsumerState<_AgentForm> createState() => _AgentFormState();
}

class _AgentFormState extends ConsumerState<_AgentForm> {
  final _formKey = GlobalKey<FormState>();
  // Viven en el State: lo escrito se conserva si falla la red (CA-23).
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  bool _submitted = false;
  String? _nameServerError;

  bool get _isEdit => widget.initial != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _nameServerError = null;
    });
    if (!_formKey.currentState!.validate()) return; // CA-5
    FocusScope.of(context).unfocus();

    final controller = ref.read(agentFormControllerProvider.notifier);
    final initial = widget.initial;
    final saved = initial == null
        ? await controller.create(
            name: _name.text,
            description: _description.text,
          )
        : await controller.update(
            initial.id,
            name: _name.text,
            description: _description.text,
          );
    if (saved == null || !mounted) return;

    if (_isEdit) {
      context.pop(); // CA-8: vuelve al detalle ya actualizado
    } else {
      // CA-6: abre el detalle para agregar fuentes; "atrás" vuelve a la lista.
      context.pushReplacement(AppRoutes.agentDetail(saved.id));
    }
  }

  void _onSubmitStateChanged(SubmitState? _, SubmitState next) {
    if (next case SubmitFailed(:final failure)) {
      setState(() {
        _nameServerError = switch (failure) {
          _ when isNameTaken(failure) => agentFailureMessage(failure), // CA-7
          ValidationFailure(:final fieldErrors) =>
            fieldErrors['name']?.firstOrNull,
          _ => null,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(agentFormControllerProvider, _onSubmitStateChanged);
    final submit = ref.watch(agentFormControllerProvider);
    final loading = submit is Submitting;

    final bannerMessage = switch (submit) {
      SubmitFailed(:final failure) when !isNameTaken(failure) =>
        agentFailureMessage(failure),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Editar agente' : 'Nuevo agente')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bannerMessage != null) ...[
                  MessageBanner(message: bannerMessage),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _name,
                  enabled: !loading,
                  autofocus: !_isEdit,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: AgentValidators.name,
                  forceErrorText: _nameServerError,
                  onChanged: (_) {
                    if (_nameServerError != null) {
                      setState(() => _nameServerError = null);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Nombre del agente',
                    hintText: 'Ej.: Asistente de la tienda',
                    prefixIcon: Icon(Icons.smart_toy_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _description,
                  enabled: !loading,
                  maxLength: 300,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  validator: AgentValidators.description,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                    hintText: '¿Para qué sirve este agente?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  label: _isEdit ? 'Guardar cambios' : 'Crear agente',
                  loading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
