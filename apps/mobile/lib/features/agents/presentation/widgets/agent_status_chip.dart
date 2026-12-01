import 'package:flutter/material.dart';

import '../../domain/entities/agent.dart';
import '../agent_labels.dart';

class AgentStatusChip extends StatelessWidget {
  const AgentStatusChip({required this.status, super.key});

  final AgentStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final published = status == AgentStatus.published;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: published
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        agentStatusLabel(status),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: published
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
