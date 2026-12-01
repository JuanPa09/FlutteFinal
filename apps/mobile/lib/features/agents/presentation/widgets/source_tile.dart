import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../../domain/entities/source.dart';
import '../agent_labels.dart';

/// Fuente de un agente: tipo, nombre o dirección, tamaño, fecha y estado (CA-19).
class SourceTile extends StatelessWidget {
  const SourceTile({required this.source, required this.onDelete, super.key});

  final Source source;
  final VoidCallback onDelete;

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
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                sourceStatusLabel(source.status),
                style: theme.textTheme.labelSmall,
              ),
            ],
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
