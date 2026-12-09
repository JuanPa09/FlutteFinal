import '../entities/order_entities.dart';

/// Spec 009: los pedidos de los agentes del admin. Lanza `Failure`; al avanzar o cancelar,
/// también [OrderStatusChanged].
abstract interface class BusinessOrdersRepository {
  /// CA-1, CA-2: de a 20, del más reciente al más antiguo.
  Future<OrdersPage> listOrders({
    OrderFilter filter = const OrderFilter(),
    String? before,
  });

  /// CA-3
  Future<int> pendingCount();

  /// CA-5, CA-7
  Future<Order> getOrder(String id);

  /// CA-8 a CA-10: [from] es el estado que ve la app.
  Future<Order> advance(String id, OrderStatus from);

  /// CA-13, CA-13c
  Future<Order> cancel(String id, OrderStatus from, String reason);
}
