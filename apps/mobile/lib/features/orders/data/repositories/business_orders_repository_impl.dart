import '../../domain/entities/order_entities.dart';
import '../../domain/repositories/business_orders_repository.dart';
import '../datasources/business_orders_remote_data_source.dart';

class BusinessOrdersRepositoryImpl implements BusinessOrdersRepository {
  BusinessOrdersRepositoryImpl(this._remote);

  final BusinessOrdersRemoteDataSource _remote;

  @override
  Future<OrdersPage> listOrders({
    OrderFilter filter = const OrderFilter(),
    String? before,
  }) => _remote.listOrders(filter: filter, before: before);

  @override
  Future<int> pendingCount() => _remote.pendingCount();

  @override
  Future<Order> getOrder(String id) => _remote.getOrder(id);

  @override
  Future<Order> advance(String id, OrderStatus from) =>
      _remote.advance(id, from);

  @override
  Future<Order> cancel(String id, OrderStatus from, String reason) =>
      _remote.cancel(id, from, reason);
}
