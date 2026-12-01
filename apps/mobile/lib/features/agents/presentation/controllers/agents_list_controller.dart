import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/agent.dart';
import '../providers/agents_usecase_providers.dart';

final agentsListProvider =
    AsyncNotifierProvider.autoDispose<AgentsListController, List<AgentSummary>>(
      AgentsListController.new,
      retry: noRetry,
    );

/// "Mis agentes" (CA-1, CA-2). El orden lo decide el servidor (última modificación).
/// Cualquier cambio en un agente o sus fuentes invalida este provider.
class AgentsListController extends AsyncNotifier<List<AgentSummary>> {
  @override
  Future<List<AgentSummary>> build() => ref.read(listAgentsProvider)();

  /// Recarga conservando la lista anterior mientras llega la nueva (pull-to-refresh).
  Future<void> refresh() async {
    ref.invalidateSelf(asReload: true);
    await future;
  }
}
