import '../domain/entities/order_entities.dart';

// Textos de la spec 008.

const ordersTitle = 'Mis pedidos';
const emptyOrdersTitle = 'Todavía no tienes pedidos';
const emptyOrdersMessage =
    'Los pedidos se hacen desde el chat con un agente que toma pedidos.';
const moreOrdersLabel = 'Ver más pedidos';

/// RN-8.1; Cancelado es de la spec 009.
String orderStatusLabel(OrderStatus status) => switch (status) {
  OrderStatus.pending => 'Pendiente',
  OrderStatus.confirmed => 'Confirmado',
  OrderStatus.shipped => 'Enviado',
  OrderStatus.delivered => 'Entregado',
  OrderStatus.cancelled => 'Cancelado',
};

/// Spec 009 (CA-13b)
String cancelledByBusinessMessage(String reason) =>
    'El negocio canceló este pedido. Motivo: $reason';

/// CA-16
String cancelNotice(String? contact) => contact == null
    ? 'Los pedidos no se pueden cancelar desde la app. Para cambios, comunícate con el negocio.'
    : 'Los pedidos no se pueden cancelar desde la app. Para cambios, escribe al negocio: $contact';

// Tarjeta de la propuesta en el chat (CA-2 a CA-11, CA-21).
const proposalTitle = 'Propuesta de pedido';
const confirmOrderLabel = 'Confirmar pedido';
const discardProposalLabel = 'Descartar';
const viewOrderLabel = 'Ver pedido';
const testOrderNotice = 'En la conversación de prueba no se crean pedidos';

String proposalStatusMessage(OrderProposal proposal) =>
    switch (proposal.status) {
      ProposalStatus.open => '',
      ProposalStatus.confirmed =>
        'Pedido ${proposal.orderNumber ?? ''} confirmado'.replaceAll('  ', ' '),
      ProposalStatus.discarded => 'Descartaste esta propuesta',
      ProposalStatus.replaced => 'Reemplazada por una propuesta más nueva',
      ProposalStatus.voided => 'Ningún producto sigue disponible',
      ProposalStatus.expired =>
        'Esta propuesta venció; pídele al agente una nueva',
    };

/// Después de confirmar (CA-11).
String orderConfirmedMessage(String number) =>
    'Pedido $number confirmado. Puedes verlo en Pedidos.';

// Hoja de datos de entrega (CA-6).
const deliveryTitle = 'Datos de entrega';
const phoneLabel = 'Teléfono';
const addressLabel = 'Dirección de entrega';
const noteLabel = 'Nota (opcional)';
const discardDeliveryTitle = '¿Descartar los datos?';
const discardDeliveryMessage = 'Lo que escribiste no se guardará.';
