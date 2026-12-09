// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderLineDto _$OrderLineDtoFromJson(Map<String, dynamic> json) =>
    _OrderLineDto(
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: json['unitPrice'] as String,
      subtotal: json['subtotal'] as String,
    );

Map<String, dynamic> _$OrderLineDtoToJson(_OrderLineDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'subtotal': instance.subtotal,
    };

_OrderProposalDto _$OrderProposalDtoFromJson(Map<String, dynamic> json) =>
    _OrderProposalDto(
      id: json['id'] as String,
      status: json['status'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderLineDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      currency: json['currency'] as String,
      total: json['total'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      changeNote: json['changeNote'] as String?,
      orderId: json['orderId'] as String?,
      orderNumber: json['orderNumber'] as String?,
      test: json['test'] as bool? ?? false,
    );

Map<String, dynamic> _$OrderProposalDtoToJson(_OrderProposalDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'items': instance.items,
      'currency': instance.currency,
      'total': instance.total,
      'expiresAt': instance.expiresAt.toIso8601String(),
      'changeNote': instance.changeNote,
      'orderId': instance.orderId,
      'orderNumber': instance.orderNumber,
      'test': instance.test,
    };

_OrderSummaryDto _$OrderSummaryDtoFromJson(Map<String, dynamic> json) =>
    _OrderSummaryDto(
      id: json['id'] as String,
      number: json['number'] as String,
      agentId: json['agentId'] as String?,
      agentName: json['agentName'] as String,
      businessName: json['businessName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      total: json['total'] as String,
      currency: json['currency'] as String,
      status: json['status'] as String,
      customerName: json['customerName'] as String?,
    );

Map<String, dynamic> _$OrderSummaryDtoToJson(_OrderSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'agentId': instance.agentId,
      'agentName': instance.agentName,
      'businessName': instance.businessName,
      'createdAt': instance.createdAt.toIso8601String(),
      'total': instance.total,
      'currency': instance.currency,
      'status': instance.status,
      'customerName': instance.customerName,
    };

_OrderStatusChangeDto _$OrderStatusChangeDtoFromJson(
  Map<String, dynamic> json,
) => _OrderStatusChangeDto(
  status: json['status'] as String,
  at: DateTime.parse(json['at'] as String),
);

Map<String, dynamic> _$OrderStatusChangeDtoToJson(
  _OrderStatusChangeDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'at': instance.at.toIso8601String(),
};

_OrdersPageDto _$OrdersPageDtoFromJson(Map<String, dynamic> json) =>
    _OrdersPageDto(
      orders: (json['orders'] as List<dynamic>)
          .map((e) => OrderSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );

Map<String, dynamic> _$OrdersPageDtoToJson(_OrdersPageDto instance) =>
    <String, dynamic>{
      'orders': instance.orders,
      'nextCursor': instance.nextCursor,
    };

_OrderDto _$OrderDtoFromJson(Map<String, dynamic> json) => _OrderDto(
  id: json['id'] as String,
  number: json['number'] as String,
  agentId: json['agentId'] as String?,
  agentName: json['agentName'] as String,
  businessName: json['businessName'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  total: json['total'] as String,
  currency: json['currency'] as String,
  status: json['status'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => OrderLineDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  customerName: json['customerName'] as String,
  phone: json['phone'] as String,
  address: json['address'] as String,
  note: json['note'] as String?,
  fallbackContact: json['fallbackContact'] as String?,
  history:
      (json['history'] as List<dynamic>?)
          ?.map((e) => OrderStatusChangeDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  cancelReason: json['cancelReason'] as String?,
);

Map<String, dynamic> _$OrderDtoToJson(_OrderDto instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'agentId': instance.agentId,
  'agentName': instance.agentName,
  'businessName': instance.businessName,
  'createdAt': instance.createdAt.toIso8601String(),
  'total': instance.total,
  'currency': instance.currency,
  'status': instance.status,
  'items': instance.items,
  'customerName': instance.customerName,
  'phone': instance.phone,
  'address': instance.address,
  'note': instance.note,
  'fallbackContact': instance.fallbackContact,
  'history': instance.history,
  'cancelReason': instance.cancelReason,
};
