import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/order_entities.dart';
import '../providers/orders_usecase_providers.dart';

part 'orders_controller.freezed.dart';

@freezed
abstract class OrdersState with _$OrdersState {
  const factory OrdersState({
    required List<OrderSummary> orders,
    String? nextCursor,
    @Default(false) bool loadingMore,
    Failure? loadMoreError,
  }) = _OrdersState;
}

/// "Mis pedidos" (spec 008, CA-13): de a 20, del más reciente al más antiguo.
final ordersProvider =
    AsyncNotifierProvider.autoDispose<OrdersController, OrdersState>(
      OrdersController.new,
      retry: noRetry,
    );

class OrdersController extends AsyncNotifier<OrdersState> {
  @override
  Future<OrdersState> build() async {
    final page = await ref.read(listOrdersProvider)();
    return OrdersState(orders: page.orders, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.nextCursor == null || current.loadingMore) {
      return;
    }
    state = AsyncData(current.copyWith(loadingMore: true, loadMoreError: null));
    try {
      final page = await ref.read(listOrdersProvider)(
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

/// CA-14
final orderDetailProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, id) => ref.read(getOrderProvider)(id),
  retry: noRetry,
);
