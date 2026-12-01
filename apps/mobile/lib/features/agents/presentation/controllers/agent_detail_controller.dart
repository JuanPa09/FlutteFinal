import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../../domain/entities/picked_image.dart';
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
///
/// Spec 003 (CA-2): mientras haya fuentes o un análisis en curso, consulta el
/// servidor periódicamente y en silencio; se detiene al terminar o al salir.
class AgentDetailController extends AsyncNotifier<AgentDetail> {
  AgentDetailController(this.agentId);

  final String agentId;
  Timer? _pollTimer;
  bool _polling = false;

  @override
  Future<AgentDetail> build() async {
    ref.onDispose(_stopPolling);
    final agent = await ref.read(getAgentProvider)(agentId);
    _syncPolling(agent);
    return agent;
  }

  /// CA-7: la fuente vuelve a Pendiente y se reanuda la consulta.
  Future<void> retrySource(String sourceId) async {
    await ref.read(retrySourceProvider)(agentId, sourceId);
    _update(
      (agent) => agent.copyWith(
        sources: [
          for (final s in agent.sources)
            s.id == sourceId
                ? s.copyWith(status: SourceStatus.pending, failureCode: null)
                : s,
        ],
        processing: true,
      ),
    );
  }

  /// CA-17: vuelve a leer todas las fuentes y a analizar el agente.
  Future<void> reprocess() async {
    await ref.read(reprocessAgentProvider)(agentId);
    await reload();
  }

  /// CA-19
  Future<void> retryAnalysis() async {
    await ref.read(retryAnalysisProvider)(agentId);
    await reload();
  }

  /// CA-12 / CA-13
  Future<void> setType(AgentTypeChoice choice) async {
    final analysis = await ref.read(setAgentTypeProvider)(agentId, choice);
    _update(
      (agent) => agent.copyWith(
        analysis: analysis,
        effectiveType: analysis.effectiveType,
      ),
    );
    await _reloadQuietly(); // spec 004: cambian los requisitos y la atención
  }

  /// CA-21
  Future<void> setCurrency(String currency) async {
    final analysis = await ref.read(setAgentCurrencyProvider)(
      agentId,
      currency,
    );
    _update((agent) => agent.copyWith(analysis: analysis));
    await _reloadQuietly(); // spec 004: cambian los requisitos y la atención
  }

  /// La acción ya se aplicó: si la recarga falla, la corrige el próximo ciclo o la
  /// próxima vez que se abra el detalle.
  Future<void> _reloadQuietly() async {
    try {
      await reload();
    } on Failure {
      // Se conserva lo que se ve.
    }
  }

  /// Vuelve a pedir el detalle sin indicador de carga (también lo usa el polling).
  Future<void> reload() async {
    final fresh = await ref.read(getAgentProvider)(agentId);
    if (!ref.mounted) return;
    final finished =
        (state.value?.needsPolling ?? false) && !fresh.needsPolling;
    state = AsyncData(fresh);
    _syncPolling(fresh);
    // Al terminar el procesamiento cambian el tipo y el estado en "Mis agentes".
    if (finished) ref.invalidate(agentsListProvider);
  }

  void _syncPolling(AgentDetail agent) {
    if (!agent.needsPolling) return _stopPolling();
    _pollTimer ??= Timer.periodic(
      ref.read(agentDetailPollIntervalProvider),
      (_) => unawaited(_poll()),
    );
  }

  Future<void> _poll() async {
    if (_polling || !ref.mounted) return;
    _polling = true;
    try {
      await reload();
    } on Failure {
      // Sin red o error puntual: se conserva lo que se ve y se intenta en el próximo ciclo.
    } finally {
      _polling = false;
    }
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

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
    // El servidor vuelve a analizar el agente: se trae el estado nuevo (y así se
    // reanuda la consulta periódica y se actualizan los requisitos para publicar).
    await _reloadQuietly();
  }

  /// CA-9. Cancela antes las subidas en curso de este agente (caso borde §6).
  Future<void> deleteAgent() async {
    if (ref.exists(uploadQueueProvider(agentId))) {
      ref.read(uploadQueueProvider(agentId).notifier).cancelAll();
    }
    await ref.read(deleteAgentProvider)(agentId);
    ref.invalidate(agentsListProvider);
  }

  /// Spec 004, CA-14, CA-16
  Future<void> publish() async {
    replace(await ref.read(publishAgentProvider)(agentId));
  }

  /// Spec 004, CA-17
  Future<void> unpublish() async {
    replace(await ref.read(unpublishAgentProvider)(agentId));
  }

  /// Spec 004, CA-8: la versión nueva hace que la imagen se descargue otra vez.
  Future<void> changeAvatar(PickedImage image) async {
    final version = await ref.read(uploadAgentAvatarProvider)(
      agentId,
      image.bytes,
      fileName: image.fileName,
    );
    _update((agent) => agent.copyWith(avatarVersion: version));
  }

  /// Spec 004, CA-10: vuelve a las iniciales.
  Future<void> removeAvatar() async {
    await ref.read(removeAgentAvatarProvider)(agentId);
    _update((agent) => agent.copyWith(avatarVersion: null));
  }

  /// Tras editar el nombre o la descripción (T12).
  void replace(AgentDetail agent) {
    if (ref.mounted) {
      state = AsyncData(agent);
      _syncPolling(agent);
    }
    ref.invalidate(agentsListProvider);
  }

  void _update(AgentDetail Function(AgentDetail) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current != null) {
      final next = change(current);
      state = AsyncData(next);
      _syncPolling(
        next,
      ); // p. ej. una fuente nueva queda Pendiente → se consulta
    }
    ref.invalidate(agentsListProvider);
  }
}
