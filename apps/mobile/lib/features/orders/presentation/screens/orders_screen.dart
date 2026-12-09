import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/widgets/account_menu_button.dart';
import '../../domain/entities/order_entities.dart';
import '../controllers/orders_controller.dart';
import '../orders_messages.dart';
import '../widgets/order_status_chip.dart';

/// Pestaña "Pedidos" (spec 008, CA-13, CA-15).
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    Future<void> refresh() => ref.refresh(ordersProvider.future);

    return Scaffold(
      appBar: AppBar(
        title: const Text(ordersTitle),
        actions: const [AccountMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: orders.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ErrorView(
                error: error,
                describe: failureMessage,
                onRetry: () => ref.invalidate(ordersProvider),
              ),
            ],
          ),
          data: (state) => state.orders.isEmpty
              ? const _Empty()
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    for (final order in state.orders) ...[
                      _OrderTile(order: order),
                      const Divider(height: 1),
                    ],
                    if (state.nextCursor != null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: state.loadingMore
                              ? const CircularProgressIndicator()
                              : Column(
                                  children: [
                                    if (state.loadMoreError
                                        case final error?) ...[
                                      Text(failureMessage(error)),
                                      const SizedBox(height: 8),
                                    ],
                                    OutlinedButton(
                                      onPressed: () => ref
                                          .read(ordersProvider.notifier)
                                          .loadMore(),
                                      child: Text(
                                        state.loadMoreError == null
                                            ? moreOrdersLabel
                                            : 'Reintentar',
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () => context.push(AppRoutes.consumerOrder(order.id)),
      title: Row(
        children: [
          Expanded(
            child: Text(
              order.number,
              style: theme.textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          OrderStatusChip(status: order.status),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${order.agentName} · ${order.businessName}\n'
                '${formatDate(order.createdAt)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatPrice(order.total, order.currency),
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 48),
        Icon(
          Icons.receipt_long_outlined,
          size: 56,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          emptyOrdersTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text(emptyOrdersMessage, textAlign: TextAlign.center),
      ],
    );
  }
}
