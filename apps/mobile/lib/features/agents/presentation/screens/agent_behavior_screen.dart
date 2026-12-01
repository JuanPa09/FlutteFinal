import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_config.dart';
import '../../domain/validators/agent_config_validators.dart';
import '../agent_messages.dart';
import '../behavior_labels.dart';
import '../controllers/agent_behavior_controller.dart';
import '../controllers/agent_detail_controller.dart';
import '../widgets/suggested_questions_editor.dart';

/// Comportamiento del agente (spec 004, CA-1 a CA-7).
class AgentBehaviorScreen extends ConsumerWidget {
  const AgentBehaviorScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agent = ref.watch(agentDetailProvider(agentId));
    return agent.when(
      // El polling del detalle no debe reiniciar el formulario: se toma el valor inicial
      // una vez (ver _BehaviorFormState) y los cambios de fondo no lo pisan.
      skipLoadingOnReload: true,
      data: (agent) => _BehaviorForm(agent: agent),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Comportamiento')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Comportamiento')),
        body: ErrorView(
          error: error,
          describe: agentFailureMessage,
          onRetry: () => ref.invalidate(agentDetailProvider(agentId)),
        ),
      ),
    );
  }
}

class _BehaviorForm extends ConsumerStatefulWidget {
  const _BehaviorForm({required this.agent});

  final AgentDetail agent;

  @override
  ConsumerState<_BehaviorForm> createState() => _BehaviorFormState();
}

class _BehaviorFormState extends ConsumerState<_BehaviorForm> {
  final _formKey = GlobalKey<FormState>();
  // Lo escrito vive en el State: se conserva si falla la red (como 002 CA-23).
  late final AgentConfigInput _initial = widget.agent.config.toInput();
  late final _welcome = TextEditingController(text: _initial.welcomeMessage);
  late final _instructions = TextEditingController(
    text: _initial.extraInstructions,
  );
  late final _contact = TextEditingController(text: _initial.fallbackContact);
  late AgentTone _tone = _initial.tone;
  late List<String> _questions = [..._initial.suggestedQuestions];

  bool _submitted = false;
  bool _saved = false;
  Map<String, List<String>> _serverErrors = const {};

  @override
  void dispose() {
    _welcome.dispose();
    _instructions.dispose();
    _contact.dispose();
    super.dispose();
  }

  AgentConfigInput get _input => AgentConfigInput(
    welcomeMessage: _welcome.text,
    tone: _tone,
    extraInstructions: _instructions.text,
    suggestedQuestions: _questions,
    fallbackContact: _contact.text,
  );

  /// CA-7: hay cambios sin guardar (sin contar espacios alrededor).
  bool get _dirty {
    String norm(String? v) => v?.trim() ?? '';
    final now = _input;
    return norm(now.welcomeMessage) != norm(_initial.welcomeMessage) ||
        now.tone != _initial.tone ||
        norm(now.extraInstructions) != norm(_initial.extraInstructions) ||
        norm(now.fallbackContact) != norm(_initial.fallbackContact) ||
        now.suggestedQuestions.length != _initial.suggestedQuestions.length ||
        [
          for (var i = 0; i < now.suggestedQuestions.length; i++)
            now.suggestedQuestions[i].trim() !=
                _initial.suggestedQuestions[i].trim(),
        ].any((changed) => changed);
  }

  void _changed() => setState(() => _serverErrors = const {});

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _serverErrors = const {};
    });
    final questionsError = AgentConfigValidators.questions(_questions);
    if (!_formKey.currentState!.validate() || questionsError != null) return;
    FocusScope.of(context).unfocus();

    final saved = await ref
        .read(agentBehaviorControllerProvider.notifier)
        .save(widget.agent.id, _input);
    if (saved == null || !mounted) return;

    setState(() => _saved = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Comportamiento guardado')));
    context.pop();
  }

  /// CA-7: confirmar antes de descartar cambios.
  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: '¿Descartar los cambios?',
      message: 'Los cambios que hiciste en el comportamiento no se guardarán.',
      confirmLabel: 'Descartar',
      destructive: true,
    );
    if (discard && mounted) {
      setState(() => _saved = true); // permite salir
      context.pop();
    }
  }

  void _onSubmitStateChanged(SubmitState? _, SubmitState next) {
    if (next case SubmitFailed(
      failure: ValidationFailure(:final fieldErrors),
    )) {
      setState(() => _serverErrors = fieldErrors); // CA-6
    }
  }

  String? _serverError(String field) => _serverErrors[field]?.firstOrNull;

  @override
  Widget build(BuildContext context) {
    ref.listen(agentBehaviorControllerProvider, _onSubmitStateChanged);
    final submit = ref.watch(agentBehaviorControllerProvider);
    final loading = submit is Submitting;
    final theme = Theme.of(context);

    final bannerMessage = switch (submit) {
      SubmitFailed(failure: ValidationFailure()) =>
        'Revisa los campos marcados',
      SubmitFailed(:final failure) => agentFailureMessage(failure),
      _ => null,
    };
    final questionsError =
        _serverError('suggestedQuestions') ??
        (_submitted ? AgentConfigValidators.questions(_questions) : null);

    return PopScope(
      canPop: _saved || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !loading) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Comportamiento')),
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
                  // CA-2
                  TextFormField(
                    controller: _welcome,
                    enabled: !loading,
                    maxLength: AgentConfigLimits.welcomeMessage,
                    minLines: 2,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    validator: AgentConfigValidators.welcomeMessage,
                    forceErrorText: _serverError('welcomeMessage'),
                    onChanged: (_) => _changed(),
                    decoration: InputDecoration(
                      labelText: 'Mensaje de bienvenida',
                      hintText: widget.agent.config.defaultWelcomeMessage,
                      helperText:
                          'Si lo dejas vacío se usará el mensaje sugerido.',
                      helperMaxLines: 2,
                      alignLabelWithHint: true,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // CA-3
                  Text('Tono', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  RadioGroup<AgentTone>(
                    groupValue: _tone,
                    onChanged: (tone) {
                      if (loading || tone == null) return;
                      setState(() => _tone = tone);
                    },
                    child: Column(
                      children: [
                        for (final tone in AgentTone.values)
                          RadioListTile<AgentTone>(
                            value: tone,
                            enabled: !loading,
                            contentPadding: EdgeInsets.zero,
                            title: Text(agentToneLabel(tone)),
                            subtitle: Text(agentToneExample(tone)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // CA-4
                  TextFormField(
                    controller: _instructions,
                    enabled: !loading,
                    maxLength: AgentConfigLimits.extraInstructions,
                    minLines: 3,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    validator: AgentConfigValidators.extraInstructions,
                    forceErrorText: _serverError('extraInstructions'),
                    onChanged: (_) => _changed(),
                    decoration: const InputDecoration(
                      labelText: 'Instrucciones adicionales (opcional)',
                      hintText: 'Ej.: Recomienda siempre el plan anual.',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const MessageBanner(
                    message: instructionsNotice,
                    kind: MessageBannerKind.info,
                  ),
                  const SizedBox(height: 24),
                  // CA-5
                  SuggestedQuestionsEditor(
                    questions: _questions,
                    enabled: !loading,
                    errorText: questionsError,
                    onChanged: (questions) => setState(() {
                      _questions = questions;
                      _serverErrors = const {};
                    }),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _contact,
                    enabled: !loading,
                    maxLength: AgentConfigLimits.fallbackContact,
                    textCapitalization: TextCapitalization.sentences,
                    validator: AgentConfigValidators.fallbackContact,
                    forceErrorText: _serverError('fallbackContact'),
                    onChanged: (_) => _changed(),
                    decoration: const InputDecoration(
                      labelText: 'Contacto de respaldo (opcional)',
                      hintText: 'Ej.: WhatsApp 5555-1234, de 8 a 17 h',
                      helperText:
                          'El agente lo compartirá cuando no sepa responder.',
                      helperMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  LoadingButton(
                    label: 'Guardar',
                    loading: loading,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
