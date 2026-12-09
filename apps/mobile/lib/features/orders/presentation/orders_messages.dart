import '../domain/entities/order_entities.dart';

// Textos de la spec 008.

const ordersTitle = 'Mis pedidos';
const emptyOrdersTitle = 'Todavía no tienes pedidos';
const emptyOrdersMessage =
    'Los pedidos se hacen desde el chat con un agente que toma pedidos.';
const moreOrdersLabel = 'Ver más pedidos';

/// RN-8.1
String orderStatusLabel(OrderStatus status) => switch (status) {
  OrderStatus.pending => 'Pendiente',
  OrderStatus.confirmed => 'Confirmado',
  OrderStatus.shipped => 'Enviado',
  OrderStatus.delivered => 'Entregado',
};

/// CA-16
String cancelNotice(String? contact) => contact == null
    ? 'Los pedidos no se pueden cancelar desde la app. Para cambios, comunícate con el negocio.'
    : 'Los pedidos no se pueden cancelar desde la app. Para cambios, escribe al negocio: $contact';
