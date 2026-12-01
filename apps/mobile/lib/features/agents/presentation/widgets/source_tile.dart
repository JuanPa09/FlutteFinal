import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../../domain/entities/source.dart';
import '../agent_labels.dart';
import '../ingestion_messages.dart';

/// Fuente de un agente: tipo, nombre o dirección, tamaño, fecha y estado
/// (spec 002 CA-19; spec 003 CA-1, CA-2, CA-7).
class SourceTile extends StatelessWidget {
  const SourceTile({
    required this.source,
    required this.onDelete,
    this.onRetry,
    super.key,
  });

  final Source source;
  final VoidCallback onDelete;

  /// CA-7: solo se ofrece si la fuente está Con error.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [
      if (source.type == SourceType.url) 'Página web',
      if (source.sizeBytes case final size?) formatBytes(size),
      formatRelativeDate(source.createdAt),
    ].join(' · ');

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Icon(_iconFor(source), color: theme.colorScheme.primary),
      title: Text(source.label, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details),
          const SizedBox(height: 4),
          _SourceStatusRow(source: source),
          if (source.status == SourceStatus.failed && onRetry != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reintentar'),
              ),
            ),
        ],
      ),
      trailing: IconButton(
        tooltip: 'Quitar fuente',
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
    );
  }

  static IconData _iconFor(Source source) {
    if (source.type == SourceType.url) return Icons.link;
    final name = source.fileName?.toLowerCase() ?? '';
    if (name.endsWith('.pdf')) return Icons.picture_as_pdf_outlined;
    if (name.endsWith('.csv')) return Icons.table_chart_outlined;
    return Icons.description_outlined;
  }
}

class _SourceStatusRow extends StatelessWidget {
  const _SourceStatusRow({required this.source});

  final Source source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.labelSmall;

    final (Widget icon, String text, Color? color) = switch (source.status) {
      SourceStatus.pending => (
        Icon(Icons.schedule, size: 14, color: colors.onSurfaceVariant),
        sourceStatusLabel(source.status),
        null,
      ),
      SourceStatus.processing => (
        const SizedBox.square(
          dimension: 12,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        sourceStatusLabel(source.status),
        null,
      ),
      SourceStatus.ready => (
        Icon(Icons.check_circle, size: 14, color: colors.primary),
        sourceStatusLabel(source.status),
        colors.primary,
      ),
      SourceStatus.failed => (
        Icon(Icons.error, size: 14, color: colors.error),
        '${sourceStatusLabel(source.status)}: ${sourceFailureMessage(source.failureCode)}',
        colors.error,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: icon),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: style?.copyWith(color: color)),
        ),
      ],
    );
  }
}
