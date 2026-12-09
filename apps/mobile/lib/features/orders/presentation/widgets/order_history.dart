import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../../domain/entities/order_entities.dart';
import '../orders_messages.dart';

/// Spec 009 (CA-7): cuándo pasó el pedido a cada estado. Lo ven el admin y el consumidor.
class OrderHistory extends StatelessWidget {
  const OrderHistory({required this.history, super.key});

  final List<OrderStatusChange> history;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final change in history)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(
                change.status == OrderStatus.cancelled
                    ? Icons.cancel_outlined
                    : Icons.check_circle_outline,
                size: 18,
                color: change.status == OrderStatus.cancelled
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(orderStatusLabel(change.status))),
              Text(formatDateTime(change.at)),
            ],
          ),
        ),
    ],
  );
}
