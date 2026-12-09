import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/order_entities.dart';
import '../business_orders_messages.dart';
import '../controllers/business_order_detail_controller.dart';
import '../widgets/cancel_order_sheet.dart';
import '../widgets/order_history.dart';
import '../widgets/order_status_chip.dart';

/// Spec 009 (CA-5 a CA-13c): el detalle de un pedido para el admin, con su única acción.
class BusinessOrderDetailScreen extends ConsumerWidget {
  const BusinessOrderDetailScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(businessOrderDetailProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text(order.value?.summary.number ?? 'Pedido')),
      body: order.when(
        skipLoadingOnRefresh: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          error: error,
          describe: (failure) => failure is NotFoundFailure
              ? 'No encontramos este pedido'
              : failureMessage(failure),
          onRetry: () => ref.invalidate(businessOrderDetailProvider(orderId)),
        ),
        data: (order) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(businessOrderDetailProvider(orderId).future),
          child: _Detail(order: order),
        ),
      ),
    );
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.order});

  final Order order;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  bool _busy = false;

  Order get order => widget.order;

  void _show(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  /// CA-8, CA-9: confirmar y avanzar; CA-10: si ya cambió, se ve el actual.
  Future<void> _advance(OrderStatus next) async {
    final confirmed = await showConfirmDialog(
      context,
      title: advanceConfirmTitle(order.summary.number, next),
      message: advanceConfirmMessage,
      confirmLabel: advanceLabel(next),
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      final updated = await ref
          .read(businessOrderDetailProvider(order.summary.id).notifier)
          .advance();
      _show(
        statusChangedMessage(updated.summary.number, updated.summary.status),
      );
    } on OrderStatusChanged catch (changed) {
      _show(changed.message);
    } on Failure catch (failure) {
      _show(failureMessage(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// CA-13
  Future<void> _cancel() async {
    final message = await showCancelOrderSheet(context, order);
    if (message != null && mounted) _show(message);
  }

  /// CA-6
  Future<void> _call() async {
    final opened = await ref.read(phoneDialerProvider)(order.phone);
    if (!opened && mounted) _show(callFailedMessage);
  }

  Future<void> _copy(String text, String message) async {
    await copyToClipboard(text);
    if (mounted) _show(message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = order.summary;
    final next = summary.status.next;
    String money(String value) => formatPrice(value, summary.currency);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                summary.agentName,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            OrderStatusChip(status: summary.status),
          ],
        ),
        const SizedBox(height: 4),
        Text('Pedido del ${formatDateTime(summary.createdAt)}'),
        if (order.cancelReason case final reason?
            when summary.status == OrderStatus.cancelled) ...[
          const SizedBox(height: 12),
          MessageBanner(
            kind: MessageBannerKind.info,
            message: '$cancelReasonTitle: $reason',
          ),
        ],
        // CA-8: una sola acción, la del siguiente estado; CA-13: cancelar si se puede.
        if (next != null || summary.status.canCancel) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (next != null)
                FilledButton(
                  onPressed: _busy ? null : () => _advance(next),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(advanceLabel(next)),
                ),
              if (summary.status.canCancel)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: _busy ? null : _cancel,
                  child: const Text(cancelOrderLabel),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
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
        Text(deliverySectionTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Text(order.customerName, style: theme.textTheme.bodyLarge),
        Row(
          children: [
            Expanded(child: Text(order.phone)),
            IconButton(
              tooltip: callLabel,
              icon: const Icon(Icons.call_outlined),
              onPressed: _call,
            ),
            IconButton(
              tooltip: copyPhoneLabel,
              icon: const Icon(Icons.copy),
              onPressed: () => _copy(order.phone, phoneCopiedMessage),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text(order.address)),
            IconButton(
              tooltip: copyAddressLabel,
              icon: const Icon(Icons.copy),
              onPressed: () => _copy(order.address, addressCopiedMessage),
            ),
          ],
        ),
        if (order.note case final note?) ...[
          const SizedBox(height: 4),
          Text('Nota: $note'),
        ],
        const SizedBox(height: 24),
        Text(historySectionTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        OrderHistory(history: order.history),
      ],
    );
  }
}
