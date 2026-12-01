import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_config.dart';
import '../providers/agents_usecase_providers.dart';
import 'agent_detail_controller.dart';
import 'agents_list_controller.dart';

final agentBehaviorControllerProvider =
    NotifierProvider.autoDispose<AgentBehaviorController, SubmitState>(
      AgentBehaviorController.new,
    );

/// Guardar el comportamiento (spec 004, CA-1 a CA-7). Devuelve el agente guardado,
/// o `null` si falló (el motivo queda en el estado).
class AgentBehaviorController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitIdle();

  Future<AgentDetail?> save(String agentId, AgentConfigInput input) async {
    if (state is Submitting) return null; // sin envíos duplicados
    state = const Submitting();
    try {
      final agent = await ref.read(saveAgentConfigProvider)(agentId, input);
      // CA-7: se aplica de inmediato; el detalle muestra lo guardado.
      if (ref.exists(agentDetailProvider(agentId))) {
        ref.read(agentDetailProvider(agentId).notifier).replace(agent);
      }
      ref.invalidate(agentsListProvider);
      if (ref.mounted) state = const SubmitIdle();
      return agent;
    } on Failure catch (failure) {
      if (ref.mounted) state = SubmitFailed(failure);
      return null;
    }
  }
}
