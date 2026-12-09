import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/widgets/account_menu_button.dart';
import '../../domain/entities/order_entities.dart';
import '../business_orders_messages.dart';
import '../controllers/business_orders_controller.dart';
import '../orders_messages.dart';
import '../widgets/order_status_chip.dart';

/// Spec 009 (CA-1 a CA-4): los pedidos del admin. Con [agentId], solo los de ese agente (se abre
/// desde su detalle, CA-2).
class BusinessOrdersScreen extends ConsumerWidget {
  const BusinessOrdersScreen({this.agentId, super.key});

  final String? agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(businessOrdersProvider(agentId));
    final filter = ref.watch(orderFilterProvider(agentId));
    Future<BusinessOrdersState> refresh() {
      ref.invalidate(pendingOrdersCountProvider);
      return ref.refresh(businessOrdersProvider(agentId).future);
    }

    return Scaffold(
      appBar: AppBar(
        title: agentId == null
            ? const Text(businessOrdersTitle)
            : _AgentTitle(agentId: agentId!),
        actions: [if (agentId == null) const AccountMenuButton()],
      ),
      body: Column(
        children: [
          _Filters(agentId: agentId, filter: filter),
          Expanded(
            child: RefreshIndicator(
              onRefresh: refresh,
              child: orders.when(
                skipLoadingOnRefresh: true,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    ErrorView(
                      error: error,
                      describe: failureMessage,
                      onRetry: () =>
                          ref.invalidate(businessOrdersProvider(agentId)),
                    ),
                  ],
                ),
                data: (state) => state.orders.isEmpty
                    ? _Empty(
                        filtered:
                            state.filter.status != null ||
                            (agentId == null && state.filter.agentId != null),
                      )
                    : _OrdersList(agentId: agentId, state: state),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgentTitle extends ConsumerWidget {
  const _AgentTitle({required this.agentId});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agents = ref.watch(orderFilterAgentsProvider).value ?? const [];
    final name = agents.where((a) => a.id == agentId).firstOrNull?.name;
    return Text(name == null ? businessOrdersTitle : agentOrdersTitle(name));
  }
}

/// CA-2: estado (chips) y agente (desplegable, salvo con agente fijo).
class _Filters extends ConsumerWidget {
  const _Filters({required this.agentId, required this.filter});

  final String? agentId;
  final OrderFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(orderFilterProvider(agentId).notifier);
    final agents = agentId == null
        ? ref.watch(orderFilterAgentsProvider).value
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              for (final status in <OrderStatus?>[null, ...OrderStatus.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      status == null
                          ? allStatusesLabel
                          : orderStatusLabel(status),
                    ),
                    selected: filter.status == status,
                    onSelected: (_) => controller.setStatus(status),
                  ),
                ),
            ],
          ),
        ),
        if (agents != null && agents.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: DropdownButtonFormField<String?>(
              initialValue: filter.agentId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Agente',
                isDense: true,
              ),
              items: [
                const DropdownMenuItem(child: Text(allAgentsLabel)),
                for (final agent in agents)
                  DropdownMenuItem(
                    value: agent.id,
                    child: Text(agent.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: controller.setAgent,
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _OrdersList extends ConsumerWidget {
  const _OrdersList({required this.agentId, required this.state});

  final String? agentId;
  final BusinessOrdersState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      const Divider(height: 1),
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
                      if (state.loadMoreError case final error?) ...[
                        Text(failureMessage(error)),
                        const SizedBox(height: 8),
                      ],
                      OutlinedButton(
                        onPressed: () => ref
                            .read(businessOrdersProvider(agentId).notifier)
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
  );
}

/// CA-1: número, agente, consumidor, fecha, total y estado.
class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () => context.push(AppRoutes.adminOrder(order.id)),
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
                '${order.customerName ?? ''} · ${order.agentName}\n'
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

/// CA-4
class _Empty extends StatelessWidget {
  const _Empty({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 32),
        Icon(
          Icons.receipt_long_outlined,
          size: 56,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          filtered ? emptyFilteredOrdersTitle : emptyBusinessOrdersTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          filtered ? emptyFilteredOrdersMessage : emptyBusinessOrdersMessage,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
