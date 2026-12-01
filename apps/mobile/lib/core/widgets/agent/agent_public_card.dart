import 'package:flutter/material.dart';

/// Tarjeta del agente en el catálogo de los consumidores (spec 004, CA-11; spec 005, CA-2).
class AgentPublicCard extends StatelessWidget {
  const AgentPublicCard({
    required this.avatar,
    required this.name,
    required this.takesOrders,
    this.businessName,
    this.description,
    this.trailing,
    this.onTap,
    super.key,
  });

  /// Normalmente un `AgentAvatar` de 56 px.
  final Widget avatar;
  final String name;

  /// Spec 005, CA-2 (acordado en la 001): "de Tienda Natural".
  final String? businessName;
  final String? description;

  /// Spec 005: p. ej. el botón de favorito, arriba a la derecha.
  final Widget? trailing;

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
                    if (businessName case final business?
                        when business.isNotEmpty)
                      Text(
                        'de $business',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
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
                      const TakesOrdersLabel(),
                    ],
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: 4),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta "Toma pedidos" de un agente de Ventas (004 CA-11; también en la ficha, 005).
class TakesOrdersLabel extends StatelessWidget {
  const TakesOrdersLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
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
}
