import '../entities/order_entities.dart';

/// Spec 008. Lanza `Failure`; al confirmar, también [ProposalOutdated].
abstract interface class OrdersRepository {
  /// CA-13: de a 20, del más reciente al más antiguo.
  Future<OrdersPage> listOrders({String? before});

  /// CA-14
  Future<Order> getOrder(String id);

  /// CA-6 a CA-8
  Future<Order> confirm(String proposalId, DeliveryDetails delivery);

  /// CA-10
  Future<OrderProposal> discard(String proposalId);

  /// CA-6
  Future<DeliveryDefaults> deliveryDefaults();
}
