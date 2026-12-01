import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../../domain/entities/agent.dart';
import 'agent_avatar_view.dart';
import 'agent_status_chip.dart';

/// Agente en la lista "Mis agentes": nombre, estado y cantidad de fuentes (CA-1).
/// Spec 004: imagen (CA-10) y "Necesita atención" (CA-19).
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AgentAvatarView(
                agentId: agent.id,
                name: agent.name,
                avatarVersion: agent.avatarVersion,
              ),
              const SizedBox(width: 12),
              Expanded(child: _details(theme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(ThemeData theme) => Column(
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
      if (agent.needsAttention) ...[
        const SizedBox(height: 6),
        const _AttentionLabel(),
      ],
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
  );
}

class _AttentionLabel extends StatelessWidget {
  const _AttentionLabel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: colors.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'Necesita atención',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
