import 'package:flutter/material.dart';

/// Tarjeta del agente en el catálogo de los consumidores (spec 004, CA-11; la usa la 005).
class AgentPublicCard extends StatelessWidget {
  const AgentPublicCard({
    required this.avatar,
    required this.name,
    required this.takesOrders,
    this.description,
    this.onTap,
    super.key,
  });

  /// Normalmente un `AgentAvatar` de 56 px.
  final Widget avatar;
  final String name;
  final String? description;

  /// Agente de Ventas: muestra la etiqueta "Toma pedidos".
  final bool takesOrders;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar,
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (description case final description?) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (takesOrders) ...[
                      const SizedBox(height: 8),
                      _TakesOrdersLabel(colors: colors, theme: theme),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TakesOrdersLabel extends StatelessWidget {
  const _TakesOrdersLabel({required this.colors, required this.theme});

  final ColorScheme colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: colors.secondaryContainer,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.shopping_bag_outlined,
          size: 16,
          color: colors.onSecondaryContainer,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Toma pedidos',
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSecondaryContainer,
            ),
          ),
        ),
      ],
    ),
  );
}
