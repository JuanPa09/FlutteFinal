import '../../domain/entities/order_entities.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._remote);

  final OrdersRemoteDataSource _remote;

  @override
  Future<OrdersPage> listOrders({String? before}) =>
      _remote.listOrders(before: before);

  @override
  Future<Order> getOrder(String id) => _remote.getOrder(id);

  @override
  Future<Order> confirm(String proposalId, DeliveryDetails delivery) =>
      _remote.confirm(proposalId, delivery);

  @override
  Future<OrderProposal> discard(String proposalId) =>
      _remote.discard(proposalId);

  @override
  Future<DeliveryDefaults> deliveryDefaults() => _remote.deliveryDefaults();
}
