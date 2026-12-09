import '../../../../core/errors/failure.dart';
import '../delivery_validators.dart';
import '../entities/order_entities.dart';
import '../repositories/orders_repository.dart';

// Casos de uso de la spec 008. Todos son `async` (lección de la spec 001).

/// CA-13
class ListOrders {
  const ListOrders(this._repository);
  final OrdersRepository _repository;

  Future<OrdersPage> call({String? before}) async =>
      _repository.listOrders(before: before);
}

/// CA-14
class GetOrder {
  const GetOrder(this._repository);
  final OrdersRepository _repository;

  Future<Order> call(String id) async => _repository.getOrder(id);
}

/// CA-6, CA-6b: valida y normaliza antes de enviar (el servidor vuelve a validar).
class ConfirmProposal {
  const ConfirmProposal(this._repository);
  final OrdersRepository _repository;

  Future<Order> call(String proposalId, DeliveryDetails delivery) async {
    final errors = <String, List<String>>{
      if (validatePhone(delivery.phone) case final e?) 'phone': [e],
      if (validateAddress(delivery.address) case final e?) 'address': [e],
      if (validateNote(delivery.note ?? '') case final e?) 'note': [e],
    };
    if (errors.isNotEmpty) throw Failure.validation(fieldErrors: errors);
    final note = delivery.note?.trim();
    return _repository.confirm(
      proposalId,
      DeliveryDetails(
        phone: delivery.phone.trim(),
        address: delivery.address.trim(),
        note: note == null || note.isEmpty ? null : note,
      ),
    );
  }
}

/// CA-10
class DiscardProposal {
  const DiscardProposal(this._repository);
  final OrdersRepository _repository;

  Future<OrderProposal> call(String proposalId) async =>
      _repository.discard(proposalId);
}

/// CA-6
class GetDeliveryDefaults {
  const GetDeliveryDefaults(this._repository);
  final OrdersRepository _repository;

  Future<DeliveryDefaults> call() async => _repository.deliveryDefaults();
}
