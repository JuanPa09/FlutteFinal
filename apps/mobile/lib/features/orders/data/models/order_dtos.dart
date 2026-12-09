import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/order_entities.dart';

part 'order_dtos.freezed.dart';
part 'order_dtos.g.dart';

@freezed
abstract class OrderLineDto with _$OrderLineDto {
  const factory OrderLineDto({
    required String name,
    required int quantity,
    required String unitPrice,
    required String subtotal,
  }) = _OrderLineDto;

  const OrderLineDto._();

  factory OrderLineDto.fromJson(Map<String, dynamic> json) =>
      _$OrderLineDtoFromJson(json);

  OrderLine toDomain() => OrderLine(
    name: name,
    quantity: quantity,
    unitPrice: unitPrice,
    subtotal: subtotal,
  );
}

/// `ProposalView` del backend (plan 008 §5). También llega en el chat.
@freezed
abstract class OrderProposalDto with _$OrderProposalDto {
  const factory OrderProposalDto({
    required String id,
    required String status,
    required List<OrderLineDto> items,
    required String currency,
    required String total,
    required DateTime expiresAt,
    String? changeNote,
    String? orderId,
    String? orderNumber,
    @Default(false) bool test,
  }) = _OrderProposalDto;

  const OrderProposalDto._();

  factory OrderProposalDto.fromJson(Map<String, dynamic> json) =>
      _$OrderProposalDtoFromJson(json);

  OrderProposal toDomain() => OrderProposal(
    id: id,
    // Un estado nuevo del servidor se trata como cerrada: no se confirma por error.
    status: switch (status) {
      'open' => ProposalStatus.open,
      'confirmed' => ProposalStatus.confirmed,
      'discarded' => ProposalStatus.discarded,
      'replaced' => ProposalStatus.replaced,
      'expired' => ProposalStatus.expired,
      _ => ProposalStatus.voided,
    },
    items: items.map((i) => i.toDomain()).toList(),
    currency: currency,
    total: total,
    expiresAt: expiresAt,
    changeNote: changeNote,
    orderId: orderId,
    orderNumber: orderNumber,
    test: test,
  );
}

OrderStatus orderStatusFromApi(String value) => switch (value) {
  'pending' => OrderStatus.pending,
  'confirmed' => OrderStatus.confirmed,
  'shipped' => OrderStatus.shipped,
  'delivered' => OrderStatus.delivered,
  _ => throw FormatException('Estado de pedido desconocido: $value'),
};

@freezed
abstract class OrderSummaryDto with _$OrderSummaryDto {
  const factory OrderSummaryDto({
    required String id,
    required String number,
    String? agentId,
    required String agentName,
    required String businessName,
    required DateTime createdAt,
    required String total,
    required String currency,
    required String status,
  }) = _OrderSummaryDto;

  const OrderSummaryDto._();

  factory OrderSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$OrderSummaryDtoFromJson(json);

  OrderSummary toDomain() => OrderSummary(
    id: id,
    number: number,
    agentId: agentId,
    agentName: agentName,
    businessName: businessName,
    createdAt: createdAt,
    total: total,
    currency: currency,
    status: orderStatusFromApi(status),
  );
}

@freezed
abstract class OrdersPageDto with _$OrdersPageDto {
  const factory OrdersPageDto({
    required List<OrderSummaryDto> orders,
    String? nextCursor,
  }) = _OrdersPageDto;

  const OrdersPageDto._();

  factory OrdersPageDto.fromJson(Map<String, dynamic> json) =>
      _$OrdersPageDtoFromJson(json);

  OrdersPage toDomain() => OrdersPage(
    orders: orders.map((o) => o.toDomain()).toList(),
    nextCursor: nextCursor,
  );
}

/// `OrderView`: el resumen más el detalle (CA-14).
@freezed
abstract class OrderDto with _$OrderDto {
  const factory OrderDto({
    required String id,
    required String number,
    String? agentId,
    required String agentName,
    required String businessName,
    required DateTime createdAt,
    required String total,
    required String currency,
    required String status,
    required List<OrderLineDto> items,
    required String customerName,
    required String phone,
    required String address,
    String? note,
    String? fallbackContact,
  }) = _OrderDto;

  const OrderDto._();

  factory OrderDto.fromJson(Map<String, dynamic> json) =>
      _$OrderDtoFromJson(json);

  Order toDomain() => Order(
    summary: OrderSummary(
      id: id,
      number: number,
      agentId: agentId,
      agentName: agentName,
      businessName: businessName,
      createdAt: createdAt,
      total: total,
      currency: currency,
      status: orderStatusFromApi(status),
    ),
    items: items.map((i) => i.toDomain()).toList(),
    customerName: customerName,
    phone: phone,
    address: address,
    note: note,
    fallbackContact: fallbackContact,
  );
}
