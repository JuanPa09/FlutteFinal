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

/// CA-9
String advanceConfirmTitle(String number, OrderStatus next) =>
    next == OrderStatus.confirmed
    ? '¿Confirmar el pedido $number?'
    : '¿Marcar $number como ${_statusName(next)}?';
const advanceConfirmMessage = 'El consumidor lo verá. No se puede deshacer.';
String statusChangedMessage(String number, OrderStatus status) =>
    'Pedido $number: ${_statusName(status)}';

String _statusName(OrderStatus status) => switch (status) {
  OrderStatus.pending => 'Pendiente',
  OrderStatus.confirmed => 'Confirmado',
  OrderStatus.shipped => 'Enviado',
  OrderStatus.delivered => 'Entregado',
  OrderStatus.cancelled => 'Cancelado',
};

// CA-5, CA-6, CA-7
const deliverySectionTitle = 'Entrega';
const historySectionTitle = 'Historial';
const callLabel = 'Llamar';
const copyPhoneLabel = 'Copiar teléfono';
const copyAddressLabel = 'Copiar dirección';
const phoneCopiedMessage = 'Teléfono copiado';
const addressCopiedMessage = 'Dirección copiada';
const callFailedMessage = 'No se pudo abrir el teléfono';

// CA-13
const cancelOrderLabel = 'Cancelar pedido';
String cancelSheetTitle(String number) => 'Cancelar el pedido $number';
const cancelReasonLabel = 'Motivo';
const cancelReasonHelper = 'El consumidor lo verá en sus pedidos.';
const cancelBackLabel = 'Volver';
const discardReasonTitle = '¿Descartar el motivo?';
const discardReasonMessage = 'Se perderá lo que escribiste.';
const cancelReasonTitle = 'Motivo de la cancelación';
