import '../domain/entities/order_entities.dart';

// Textos de la spec 009 (pedidos del admin).

const businessOrdersTitle = 'Pedidos';
const allStatusesLabel = 'Todos';
const allAgentsLabel = 'Todos los agentes';
const emptyBusinessOrdersTitle = 'Todavía no hay pedidos';
const emptyBusinessOrdersMessage =
    'Los pedidos llegan desde el chat de tus agentes de Ventas publicados.';
const emptyFilteredOrdersTitle = 'No hay pedidos con este filtro';
const emptyFilteredOrdersMessage = 'Prueba con otro estado o con otro agente.';

/// CA-3: la insignia de la pestaña.
String pendingBadgeLabel(int count) => count > 99 ? '99+' : '$count';

/// CA-2: el título de la lista de un agente.
String agentOrdersTitle(String agentName) => 'Pedidos de $agentName';

/// CA-8: el botón del siguiente estado.
String advanceLabel(OrderStatus next) => switch (next) {
  OrderStatus.confirmed => 'Confirmar pedido',
  OrderStatus.shipped => 'Marcar como enviado',
  OrderStatus.delivered => 'Marcar como entregado',
  OrderStatus.pending || OrderStatus.cancelled => '',
};
