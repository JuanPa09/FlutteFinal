import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_entities.freezed.dart';

/// RN-8.1 (000, §6); `cancelled` es de la spec 009.
enum OrderStatus { pending, confirmed, shipped, delivered, cancelled }

/// Spec 009 (RN-9.1, RN-9.2): solo se avanza al siguiente estado; Entregado y Cancelado son
/// finales; se cancela solo desde Pendiente o Confirmado. Las mismas reglas que el servidor.
extension OrderStatusFlow on OrderStatus {
  OrderStatus? get next => switch (this) {
    OrderStatus.pending => OrderStatus.confirmed,
    OrderStatus.confirmed => OrderStatus.shipped,
    OrderStatus.shipped => OrderStatus.delivered,
    OrderStatus.delivered || OrderStatus.cancelled => null,
  };

  bool get canCancel =>
      this == OrderStatus.pending || this == OrderStatus.confirmed;
}

/// Spec 009 (CA-7): cuándo pasó el pedido a un estado.
@freezed
abstract class OrderStatusChange with _$OrderStatusChange {
  const factory OrderStatusChange({
    required OrderStatus status,
    required DateTime at,
  }) = _OrderStatusChange;
}

/// Estado de una propuesta del agente. `expired` lo calcula el servidor (CA-9).
enum ProposalStatus { open, confirmed, discarded, replaced, voided, expired }

/// Una línea de la propuesta o del pedido. Precios como texto con 2 decimales.
@freezed
abstract class OrderLine with _$OrderLine {
  const factory OrderLine({
    required String name,
    required int quantity,
    required String unitPrice,
    required String subtotal,
  }) = _OrderLine;
}

/// Propuesta de pedido del agente (spec 008, CA-2). Solo el consumidor la confirma.
@freezed
abstract class OrderProposal with _$OrderProposal {
  const factory OrderProposal({
    required String id,
    required ProposalStatus status,
    required List<OrderLine> items,
    required String currency,
    required String total,
    required DateTime expiresAt,

    /// CA-7: qué cambió al intentar confirmar.
    String? changeNote,
    String? orderId,
    String? orderNumber,

    /// CA-21: de la conversación de prueba del admin; no se confirma.
    @Default(false) bool test,
  }) = _OrderProposal;

  const OrderProposal._();

  bool get canConfirm => status == ProposalStatus.open && !test;
}

/// Un pedido en "Mis pedidos" (CA-13).
@freezed
abstract class OrderSummary with _$OrderSummary {
  const factory OrderSummary({
    required String id,
    required String number,
    String? agentId,
    required String agentName,
    required String businessName,
    required DateTime createdAt,
    required String total,
    required String currency,
    required OrderStatus status,

    /// Spec 009 (CA-1): solo en la lista del admin.
    String? customerName,
  }) = _OrderSummary;
}

@freezed
abstract class OrdersPage with _$OrdersPage {
  const factory OrdersPage({
    required List<OrderSummary> orders,
    String? nextCursor,
  }) = _OrdersPage;
}

/// Detalle de un pedido (CA-14), tal como se confirmó (RN-8.2).
@freezed
abstract class Order with _$Order {
  const factory Order({
    required OrderSummary summary,
    required List<OrderLine> items,
    required String customerName,
    required String phone,
    required String address,
    String? note,

    /// CA-16: el contacto del negocio para pedir cambios.
    String? fallbackContact,

    /// Spec 009 (CA-7): cuándo pasó a cada estado.
    @Default([]) List<OrderStatusChange> history,

    /// Spec 009 (CA-13b): el motivo que escribió el negocio, si se canceló.
    String? cancelReason,
  }) = _Order;
}

/// Datos de entrega al confirmar (CA-6).
@freezed
abstract class DeliveryDetails with _$DeliveryDetails {
  const factory DeliveryDetails({
    required String phone,
    required String address,
    String? note,
  }) = _DeliveryDetails;
}

/// CA-6: los datos del último pedido, para no escribirlos de nuevo.
@freezed
abstract class DeliveryDefaults with _$DeliveryDefaults {
  const factory DeliveryDefaults({String? phone, String? address}) =
      _DeliveryDefaults;
}

/// CA-7, CA-9, CA-10, CA-20: la propuesta ya no se puede confirmar tal como estaba.
/// [proposal] es como quedó (actualizada o cerrada); null si el agente ya no toma pedidos.
class ProposalOutdated implements Exception {
  const ProposalOutdated({
    required this.code,
    required this.message,
    this.proposal,
  });

  /// `PROPOSAL_CHANGED`, `PROPOSAL_CLOSED`, `AGENT_NOT_TAKING_ORDERS` o `PENDING_LIMIT`.
  final String code;
  final String message;
  final OrderProposal? proposal;
}

/// Spec 009 (CA-2): filtros de la lista del admin.
@freezed
abstract class OrderFilter with _$OrderFilter {
  const factory OrderFilter({OrderStatus? status, String? agentId}) =
      _OrderFilter;
}

/// Spec 009 (CA-10, CA-13c): el pedido ya cambió de estado; [order] es como está ahora.
class OrderStatusChanged implements Exception {
  const OrderStatusChanged({required this.message, required this.order});

  final String message;
  final Order order;
}
