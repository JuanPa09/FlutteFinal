import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../agent_messages.dart';
import '../controllers/upload_queue_controller.dart';

/// Archivo en la cola de subida: en espera, subiendo con progreso, fallido o rechazado (CA-15).
class UploadItemTile extends StatelessWidget {
  const UploadItemTile({
    required this.item,
    required this.onRetry,
    required this.onDismiss,
    super.key,
  });

  final UploadItem item;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final error = switch (item.status) {
      UploadStatus.rejected => item.rejection,
      UploadStatus.failed =>
        item.failure == null ? null : agentFailureMessage(item.failure!),
      _ => null,
    };

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Icon(
        error == null ? Icons.upload_file_outlined : Icons.error_outline,
        color: error == null ? colors.primary : colors.error,
      ),
      title: Text(item.file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          switch (item.status) {
            UploadStatus.queued => Text(
              'En espera · ${formatBytes(item.file.sizeBytes)}',
            ),
            UploadStatus.uploading => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(value: item.progress),
                const SizedBox(height: 4),
                Text('Subiendo… ${(item.progress * 100).round()} %'),
              ],
            ),
            UploadStatus.failed || UploadStatus.rejected => Text(
              error ?? '',
              style: TextStyle(color: colors.error),
            ),
          },
        ],
      ),
      trailing: switch (item.status) {
        UploadStatus.failed => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Reintentar',
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
            ),
            IconButton(
              tooltip: 'Descartar',
              icon: const Icon(Icons.close),
              onPressed: onDismiss,
            ),
          ],
        ),
        UploadStatus.rejected => IconButton(
          tooltip: 'Descartar',
          icon: const Icon(Icons.close),
          onPressed: onDismiss,
        ),
        _ => null,
      },
    );
  }
}
