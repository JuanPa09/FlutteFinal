import '../../../../core/errors/failure.dart';
import '../delivery_validators.dart';
import '../entities/order_entities.dart';
import '../repositories/business_orders_repository.dart';

// Casos de uso de la spec 009. Todos son `async` (lección de la spec 001).

/// CA-1, CA-2
class ListBusinessOrders {
  const ListBusinessOrders(this._repository);
  final BusinessOrdersRepository _repository;

  Future<OrdersPage> call({
    OrderFilter filter = const OrderFilter(),
    String? before,
  }) async => _repository.listOrders(filter: filter, before: before);
}

/// CA-3
class CountPendingOrders {
  const CountPendingOrders(this._repository);
  final BusinessOrdersRepository _repository;

  Future<int> call() async => _repository.pendingCount();
}

/// CA-5, CA-7
class GetBusinessOrder {
  const GetBusinessOrder(this._repository);
  final BusinessOrdersRepository _repository;

  Future<Order> call(String id) async => _repository.getOrder(id);
}

/// CA-8, RN-9.1: solo si el estado tiene siguiente (el servidor vuelve a verificarlo).
class AdvanceOrder {
  const AdvanceOrder(this._repository);
  final BusinessOrdersRepository _repository;

  Future<Order> call(Order order) async {
    if (order.summary.status.next == null) {
      // La UI no ofrece la acción: es un error de programación.
      throw StateError('El estado ${order.summary.status} no tiene siguiente');
    }
    return _repository.advance(order.summary.id, order.summary.status);
  }
}

/// CA-13: valida el motivo y lo envía sin espacios al inicio ni al final.
class CancelOrder {
  const CancelOrder(this._repository);
  final BusinessOrdersRepository _repository;

  Future<Order> call(Order order, String reason) async {
    if (!order.summary.status.canCancel) {
      throw StateError('El estado ${order.summary.status} no se cancela');
    }
    if (validateCancelReason(reason) case final error?) {
      throw Failure.validation(
        fieldErrors: {
          'reason': [error],
        },
      );
    }
    return _repository.cancel(
      order.summary.id,
      order.summary.status,
      reason.trim(),
    );
  }
}
