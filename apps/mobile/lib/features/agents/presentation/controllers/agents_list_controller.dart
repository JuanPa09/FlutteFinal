import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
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
///
/// Spec 003: mientras algún agente esté procesando, se consulta periódicamente.
class AgentsListController extends AsyncNotifier<List<AgentSummary>> {
  Timer? _pollTimer;

  @override
  Future<List<AgentSummary>> build() async {
    ref.onDispose(_stopPolling);
    final agents = await ref.read(listAgentsProvider)();
    _syncPolling(agents);
    return agents;
  }

  void _syncPolling(List<AgentSummary> agents) {
    if (!agents.any((a) => a.processing)) return _stopPolling();
    _pollTimer ??= Timer.periodic(
      ref.read(agentsListPollIntervalProvider),
      (_) => unawaited(_poll()),
    );
  }

  Future<void> _poll() async {
    try {
      final agents = await ref.read(listAgentsProvider)();
      if (!ref.mounted) return;
      state = AsyncData(agents);
      _syncPolling(agents);
    } on Failure {
      // se reintenta en el próximo ciclo
    }
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Recarga conservando la lista anterior mientras llega la nueva (pull-to-refresh).
  Future<void> refresh() async {
    ref.invalidateSelf(asReload: true);
    await future;
  }
}
