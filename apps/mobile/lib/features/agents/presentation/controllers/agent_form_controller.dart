import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../domain/entities/agent.dart';
import '../providers/agents_usecase_providers.dart';
import 'agent_detail_controller.dart';
import 'agents_list_controller.dart';

final agentFormControllerProvider =
    NotifierProvider.autoDispose<AgentFormController, SubmitState>(
      AgentFormController.new,
    );

/// Envío del formulario de agente (CA-5 a CA-8, CA-10).
/// Devuelve el agente guardado, o `null` si falló (el motivo queda en el estado).
class AgentFormController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitIdle();

  Future<AgentDetail?> create({required String name, String? description}) =>
      _submit(() async {
        final agent = await ref.read(createAgentProvider)(
          name: name,
          description: description,
        );
        ref.invalidate(agentsListProvider);
        return agent;
      });

  Future<AgentDetail?> update(
    String id, {
    required String name,
    String? description,
  }) => _submit(() async {
    final agent = await ref.read(updateAgentProvider)(
      id,
      name: name,
      description: description,
    );
    if (ref.exists(agentDetailProvider(id))) {
      ref.read(agentDetailProvider(id).notifier).replace(agent);
    } else {
      ref.invalidate(agentsListProvider);
    }
    return agent;
  });

  Future<AgentDetail?> _submit(Future<AgentDetail> Function() action) async {
    if (state is Submitting) return null; // sin envíos duplicados
    state = const Submitting();
    try {
      final agent = await action();
      if (ref.mounted) state = const SubmitIdle();
      return agent;
    } on Failure catch (failure) {
      if (ref.mounted) state = SubmitFailed(failure);
      return null;
    }
  }
}
