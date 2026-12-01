import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/picked_file.dart';
import '../../domain/entities/upload_cancellation.dart';
import '../../domain/validators/file_rules.dart';
import '../providers/agents_usecase_providers.dart';
import 'agent_detail_controller.dart';
import 'agents_list_controller.dart';

enum UploadStatus { queued, uploading, failed, rejected }

/// Un archivo en la cola de subida de un agente (CA-15).
class UploadItem {
  const UploadItem({
    required this.id,
    required this.file,
    required this.status,
    this.progress = 0,
    this.failure,
    this.rejection,
  });

  final int id;
  final PickedFile file;
  final UploadStatus status;

  /// 0 a 1 mientras sube.
  final double progress;

  /// Motivo del fallo al subir (se puede reintentar).
  final Failure? failure;

  /// Motivo del rechazo local (formato, tamaño). No se reintenta.
  final String? rejection;

  bool get isActive =>
      status == UploadStatus.queued || status == UploadStatus.uploading;

  UploadItem copyWith({
    UploadStatus? status,
    double? progress,
    Failure? failure,
  }) => UploadItem(
    id: id,
    file: file,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    failure: failure,
    rejection: rejection,
  );
}

/// Resultado de encolar una selección de archivos.
class EnqueueResult {
  const EnqueueResult({
    required this.queued,
    required this.rejected,
    required this.overLimit,
  });

  final int queued;
  final int rejected;

  /// Archivos válidos que no se encolaron por el límite de fuentes (caso borde §6).
  final int overLimit;
}

/// Límite de fuentes por agente del MVP (RN-2.6). El servidor es la autoridad.
const maxSourcesPerAgent = 20;

/// Cola de subida de un agente: valida, sube de a un archivo, informa el progreso,
/// permite reintentar los fallidos y se cancela si se elimina el agente (CA-11 a CA-15, CA-21).
///
/// No es autoDispose: la subida sigue aunque el admin vuelva a "Mis agentes".
final uploadQueueProvider =
    NotifierProvider.family<UploadQueueController, List<UploadItem>, String>(
      UploadQueueController.new,
    );

class UploadQueueController extends Notifier<List<UploadItem>> {
  UploadQueueController(this.agentId);

  final String agentId;

  var _nextId = 0;
  var _processing = false;
  var _cancellation = UploadCancellation();

  @override
  List<UploadItem> build() => const [];

  /// Valida y encola. [currentSourceCount] = fuentes ya guardadas en el agente.
  EnqueueResult enqueue(
    List<PickedFile> files, {
    required int currentSourceCount,
  }) {
    final active = state.where((item) => item.isActive).length;
    var available = maxSourcesPerAgent - currentSourceCount - active;
    var queued = 0;
    var rejected = 0;
    var overLimit = 0;
    final added = <UploadItem>[];

    for (final file in files) {
      final rejection = FileRules.rejectionFor(file); // CA-12, CA-13
      if (rejection != null) {
        rejected++;
        added.add(
          UploadItem(
            id: _nextId++,
            file: file,
            status: UploadStatus.rejected,
            rejection: rejection,
          ),
        );
      } else if (available <= 0) {
        overLimit++; // CA-21
      } else {
        available--;
        queued++;
        added.add(
          UploadItem(id: _nextId++, file: file, status: UploadStatus.queued),
        );
      }
    }

    state = [...state, ...added];
    unawaited(_processQueue());
    return EnqueueResult(
      queued: queued,
      rejected: rejected,
      overLimit: overLimit,
    );
  }

  /// CA-15: un archivo que falló vuelve a la cola.
  void retry(int itemId) {
    _replace(
      itemId,
      (item) => item.copyWith(status: UploadStatus.queued, progress: 0),
    );
    unawaited(_processQueue());
  }

  /// Quita de la vista un archivo rechazado o fallido.
  void dismiss(int itemId) {
    state = state.where((item) => item.id != itemId || item.isActive).toList();
  }

  /// Caso borde §6: al eliminar el agente se cancela todo.
  void cancelAll() {
    _cancellation.cancel();
    _cancellation = UploadCancellation();
    state = const [];
  }

  /// Sube de a un archivo, en orden (progreso predecible y respeto del límite).
  Future<void> _processQueue() async {
    if (_processing) return;
    _processing = true;
    try {
      while (true) {
        final next = state
            .where((i) => i.status == UploadStatus.queued)
            .firstOrNull;
        if (next == null) break;
        await _upload(next);
      }
    } finally {
      _processing = false;
    }
  }

  Future<void> _upload(UploadItem item) async {
    _replace(
      item.id,
      (i) => i.copyWith(status: UploadStatus.uploading, progress: 0),
    );
    var lastReported = 0.0;
    try {
      final source = await ref.read(uploadSourceFileProvider)(
        agentId,
        item.file,
        cancellation: _cancellation,
        onProgress: (sent, total) {
          if (total <= 0) return;
          final progress = sent / total;
          // Se informa cada 2 % para no reconstruir la UI en cada bloque de bytes.
          if (progress - lastReported >= 0.02 || progress >= 1) {
            lastReported = progress;
            _replace(item.id, (i) => i.copyWith(progress: progress));
          }
        },
      );
      state = state.where((i) => i.id != item.id).toList();
      if (ref.exists(agentDetailProvider(agentId))) {
        ref.read(agentDetailProvider(agentId).notifier).sourceAdded(source);
      } else {
        ref.invalidate(agentsListProvider);
      }
    } on UploadCancelled {
      // cancelAll() ya vació la cola.
    } on Failure catch (failure) {
      _replace(
        item.id,
        (i) => i.copyWith(status: UploadStatus.failed, failure: failure),
      );
    }
  }

  void _replace(int itemId, UploadItem Function(UploadItem) change) {
    state = [for (final item in state) item.id == itemId ? change(item) : item];
  }
}
