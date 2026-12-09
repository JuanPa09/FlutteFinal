import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/order_entities.dart';
import '../controllers/orders_controller.dart';
import '../orders_messages.dart';
import '../widgets/order_history.dart';
import '../widgets/order_status_chip.dart';

/// Detalle de un pedido (spec 008, CA-14, CA-16), tal como se confirmó.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderDetailProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text(order.value?.summary.number ?? 'Pedido')),
      body: order.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          error: error,
          describe: (failure) => failure is NotFoundFailure
              ? 'No encontramos este pedido'
              : failureMessage(failure),
          onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
        ),
        data: (order) => _Detail(order: order),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = order.summary;
    String money(String value) => formatPrice(value, summary.currency);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${summary.agentName} · ${summary.businessName}',
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            OrderStatusChip(status: summary.status),
          ],
        ),
        const SizedBox(height: 4),
        Text('Pedido del ${formatDate(summary.createdAt)}'),
        // Spec 009 (CA-13b): el motivo que escribió el negocio.
        if (order.cancelReason case final reason?
            when summary.status == OrderStatus.cancelled) ...[
          const SizedBox(height: 12),
          MessageBanner(
            kind: MessageBannerKind.info,
            message: cancelledByBusinessMessage(reason),
          ),
        ],
        const SizedBox(height: 16),
        Text('Productos', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final line in order.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${line.quantity} × ${line.name}\n'
                    '${money(line.unitPrice)} c/u',
                  ),
                ),
                const SizedBox(width: 8),
                Text(money(line.subtotal)),
              ],
            ),
          ),
        const Divider(),
        Row(
          children: [
            Expanded(child: Text('Total', style: theme.textTheme.titleMedium)),
            Text(money(summary.total), style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 24),
        Text('Entrega', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Text(order.customerName),
        Text(order.phone),
        Text(order.address),
        if (order.note case final note?) ...[
          const SizedBox(height: 4),
          Text('Nota: $note'),
        ],
        // Spec 009 (CA-7)
        const SizedBox(height: 24),
        Text('Historial', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        OrderHistory(history: order.history),
        if (summary.status != OrderStatus.cancelled) ...[
          const SizedBox(height: 24),
          MessageBanner(
            kind: MessageBannerKind.info,
            message: cancelNotice(order.fallbackContact),
          ),
        ],
      ],
    );
  }
}
