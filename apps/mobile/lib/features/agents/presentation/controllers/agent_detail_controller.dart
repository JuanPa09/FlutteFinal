import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/source.dart';
import '../providers/agents_usecase_providers.dart';
import 'agents_list_controller.dart';
import 'upload_queue_controller.dart';

final agentDetailProvider = AsyncNotifierProvider.autoDispose
    .family<AgentDetailController, AgentDetail, String>(
      AgentDetailController.new,
      retry: noRetry,
    );

/// Detalle de un agente con sus fuentes (CA-19).
///
/// Las acciones lanzan `Failure` para que la pantalla muestre el mensaje; si salen
/// bien, actualizan el detalle localmente e invalidan la lista (conteo y orden, CA-2).
class AgentDetailController extends AsyncNotifier<AgentDetail> {
  AgentDetailController(this.agentId);

  final String agentId;

  @override
  Future<AgentDetail> build() => ref.read(getAgentProvider)(agentId);

  /// CA-16 a CA-18
  Future<Source> addUrl(String url) async {
    final source = await ref.read(addSourceUrlProvider)(agentId, url);
    sourceAdded(source);
    return source;
  }

  /// Agrega al inicio una fuente recién creada (también la usa la cola de subida).
  void sourceAdded(Source source) {
    _update(
      (agent) => agent.copyWith(
        sources: [source, ...agent.sources],
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// CA-20
  Future<void> deleteSource(String sourceId) async {
    await ref.read(deleteSourceProvider)(agentId, sourceId);
    _update(
      (agent) => agent.copyWith(
        sources: agent.sources.where((s) => s.id != sourceId).toList(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// CA-9. Cancela antes las subidas en curso de este agente (caso borde §6).
  Future<void> deleteAgent() async {
    if (ref.exists(uploadQueueProvider(agentId))) {
      ref.read(uploadQueueProvider(agentId).notifier).cancelAll();
    }
    await ref.read(deleteAgentProvider)(agentId);
    ref.invalidate(agentsListProvider);
  }

  /// Tras editar el nombre o la descripción (T12).
  void replace(AgentDetail agent) {
    if (ref.mounted) state = AsyncData(agent);
    ref.invalidate(agentsListProvider);
  }

  void _update(AgentDetail Function(AgentDetail) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
    ref.invalidate(agentsListProvider);
  }
}
