import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../../domain/entities/agent.dart';
import 'agent_status_chip.dart';

/// Agente en la lista "Mis agentes": nombre, estado y cantidad de fuentes (CA-1).
class AgentCard extends StatelessWidget {
  const AgentCard({required this.agent, required this.onTap, super.key});

  final AgentSummary agent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      agent.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AgentStatusChip(status: agent.status),
                ],
              ),
              if (agent.description case final description?) ...[
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  // Flexible + ellipsis: no se desborda en pantallas angostas
                  // ni con letra grande (accesibilidad).
                  Flexible(
                    child: Text(
                      formatSourceCount(agent.sourceCount),
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Actualizado ${formatRelativeDate(agent.updatedAt)}',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
