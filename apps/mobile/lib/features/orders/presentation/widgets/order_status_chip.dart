import 'package:flutter/material.dart';

import '../../domain/entities/order_entities.dart';
import '../orders_messages.dart';

/// RN-8.1: el estado de un pedido, con un color por estado.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (status) {
      OrderStatus.pending => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
        Icons.schedule,
      ),
      OrderStatus.confirmed => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.thumb_up_alt_outlined,
      ),
      OrderStatus.shipped => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        Icons.local_shipping_outlined,
      ),
      OrderStatus.delivered => (
        colors.surfaceContainerHighest,
        colors.onSurface,
        Icons.check_circle_outline,
      ),
      // Spec 009 (CA-13b)
      OrderStatus.cancelled => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.cancel_outlined,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 4),
          Text(
            orderStatusLabel(status),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}
