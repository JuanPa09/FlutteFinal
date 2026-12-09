import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/no_retry.dart';
import '../../../agents/domain/entities/agent.dart';
import '../../../agents/presentation/providers/agents_usecase_providers.dart';
import '../../domain/entities/order_entities.dart';
import '../providers/orders_usecase_providers.dart';

part 'business_orders_controller.freezed.dart';

/// CA-3: la cantidad de Pendientes en la pestaña. Se invalida al volver a la app, al abrir la
/// pestaña y después de avanzar o cancelar (RN-9.5: no hay push).
final pendingOrdersCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.read(countPendingOrdersProvider)(),
  retry: noRetry,
);

/// CA-2: los agentes del admin para el filtro.
final orderFilterAgentsProvider =
    FutureProvider.autoDispose<List<AgentSummary>>(
      (ref) => ref.read(listAgentsProvider)(),
      retry: noRetry,
    );

/// Spec 009 (CA-2): el filtro de la lista. Con un agente fijo (desde su detalle), ese agente
/// no se puede cambiar.
final orderFilterProvider = NotifierProvider.autoDispose
    .family<OrderFilterController, OrderFilter, String?>(
      OrderFilterController.new,
    );

class OrderFilterController extends Notifier<OrderFilter> {
  OrderFilterController(this.fixedAgentId);

  final String? fixedAgentId;

  @override
  OrderFilter build() => OrderFilter(agentId: fixedAgentId);

  void setStatus(OrderStatus? status) =>
      state = OrderFilter(status: status, agentId: state.agentId);

  void setAgent(String? agentId) {
    if (fixedAgentId != null) return;
    state = OrderFilter(status: state.status, agentId: agentId);
  }
}

@freezed
abstract class BusinessOrdersState with _$BusinessOrdersState {
  const factory BusinessOrdersState({
    required OrderFilter filter,
    required List<OrderSummary> orders,
    String? nextCursor,
    @Default(false) bool loadingMore,
    Failure? loadMoreError,
  }) = _BusinessOrdersState;
}

/// Spec 009 (CA-1, CA-2): la lista del admin, de a 20, con el filtro de [orderFilterProvider].
/// La clave es el agente fijo (o null para todos).
final businessOrdersProvider = AsyncNotifierProvider.autoDispose
    .family<BusinessOrdersController, BusinessOrdersState, String?>(
      BusinessOrdersController.new,
      retry: noRetry,
    );

class BusinessOrdersController extends AsyncNotifier<BusinessOrdersState> {
  BusinessOrdersController(this.fixedAgentId);

  final String? fixedAgentId;

  @override
  Future<BusinessOrdersState> build() async {
    final filter = ref.watch(orderFilterProvider(fixedAgentId));
    final page = await ref.read(listBusinessOrdersProvider)(filter: filter);
    return BusinessOrdersState(
      filter: filter,
      orders: page.orders,
      nextCursor: page.nextCursor,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.nextCursor == null || current.loadingMore) {
      return;
    }
    state = AsyncData(current.copyWith(loadingMore: true, loadMoreError: null));
    try {
      final page = await ref.read(listBusinessOrdersProvider)(
        filter: current.filter,
        before: current.nextCursor,
      );
      state = AsyncData(
        current.copyWith(
          orders: [...current.orders, ...page.orders],
          nextCursor: page.nextCursor,
          loadingMore: false,
        ),
      );
    } on Failure catch (failure) {
      state = AsyncData(
        current.copyWith(loadingMore: false, loadMoreError: failure),
      );
    }
  }
}
