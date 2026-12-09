import { HttpStatus } from '@nestjs/common';
import { AppException } from '../core/errors/app-exception.js';
import type {
  Order,
  OrderItem,
  OrderProposal,
  OrderStatus,
} from '../generated/prisma/client.js';
import { orderNumberLabel, ProposalLine, subtotalOf } from './order-rules.js';
import { StatusChange, statusHistory } from './order-status.js';

/** Plan 008 §5. "expired" no se guarda: se calcula con `expiresAt` (CA-9). */
export type ProposalStatusView =
  'open' | 'confirmed' | 'discarded' | 'replaced' | 'void' | 'expired';

export interface ProposalLineView extends ProposalLine {
  subtotal: string;
}

export interface ProposalView {
  id: string;
  status: ProposalStatusView;
  items: ProposalLineView[];
  currency: string;
  total: string;
  expiresAt: Date;
  changeNote: string | null;
  orderId: string | null;
  orderNumber: string | null;
  /** CA-21: propuesta de la conversación de prueba del admin; no se puede confirmar. */
  test: boolean;
}

export const withSubtotals = (lines: ProposalLine[]): ProposalLineView[] =>
  lines.map((line) => ({ ...line, subtotal: subtotalOf(line) }));

export type ProposalRow = OrderProposal & {
  order: Pick<Order, 'id' | 'number'> | null;
};

export function toProposalView(
  row: ProposalRow,
  now: Date = new Date(),
): ProposalView {
  const status: ProposalStatusView =
    row.status === 'OPEN' && row.expiresAt <= now
      ? 'expired'
      : (row.status.toLowerCase() as ProposalStatusView);
  return {
    id: row.id,
    status,
    items: withSubtotals(row.items as unknown as ProposalLine[]),
    currency: row.currency,
    total: row.total.toFixed(2),
    expiresAt: row.expiresAt,
    changeNote: row.changeNote,
    orderId: row.order?.id ?? null,
    orderNumber: row.order ? orderNumberLabel(row.order.number) : null,
    test: false,
  };
}

export const proposalInclude = {
  order: { select: { id: true, number: true } },
} as const;

/** RN-8.1, en español para el agente y la app. */
export const ORDER_STATUS_LABELS: Record<OrderStatus, string> = {
  PENDING: 'Pendiente',
  CONFIRMED: 'Confirmado',
  SHIPPED: 'Enviado',
  DELIVERED: 'Entregado',
  CANCELLED: 'Cancelado',
};

export interface OrderSummaryView {
  id: string;
  number: string;
  agentId: string | null;
  agentName: string;
  businessName: string;
  createdAt: Date;
  total: string;
  currency: string;
  status: Lowercase<OrderStatus>;
}

export interface OrderView extends OrderSummaryView {
  items: (Omit<ProposalLineView, 'productKey'> & { productKey: string })[];
  customerName: string;
  phone: string;
  address: string;
  note: string | null;
  /** CA-16: el contacto del negocio para pedir cambios, si el agente sigue existiendo. */
  fallbackContact: string | null;
  /** Spec 009 (CA-7): cuándo pasó a cada estado. */
  history: StatusChange[];
  /** Spec 009 (CA-13b): el motivo que escribió el negocio, si se canceló. */
  cancelReason: string | null;
}

export function toOrderSummary(order: Order): OrderSummaryView {
  return {
    id: order.id,
    number: orderNumberLabel(order.number),
    agentId: order.agentId,
    agentName: order.agentName,
    businessName: order.businessName,
    createdAt: order.createdAt,
    total: order.total.toFixed(2),
    currency: order.currency,
    status: order.status.toLowerCase() as Lowercase<OrderStatus>,
  };
}

export function toOrderView(
  order: Order & { items: OrderItem[] },
  fallbackContact: string | null,
): OrderView {
  return {
    ...toOrderSummary(order),
    items: [...order.items]
      .sort((a, b) => a.position - b.position)
      .map((i) => ({
        productKey: i.productKey,
        name: i.name,
        quantity: i.quantity,
        unitPrice: i.unitPrice.toFixed(2),
        subtotal: i.subtotal.toFixed(2),
      })),
    customerName: order.customerName,
    phone: order.phone,
    address: order.address,
    note: order.note,
    fallbackContact,
    history: statusHistory(order),
    cancelReason: order.cancelReason,
  };
}

/** Spec 009 (CA-1): la fila del admin suma el nombre del consumidor. */
export interface BusinessOrderSummaryView extends OrderSummaryView {
  customerName: string;
}

/** Spec 009 (CA-5, CA-7, CA-13): el detalle del admin; el contacto de respaldo no aplica. */
export type BusinessOrderView = Omit<OrderView, 'fallbackContact'>;

export const toBusinessOrderSummary = (
  order: Order,
): BusinessOrderSummaryView => ({
  ...toOrderSummary(order),
  customerName: order.customerName,
});

export function toBusinessOrderView(
  order: Order & { items: OrderItem[] },
): BusinessOrderView {
  const { fallbackContact: _, ...view } = toOrderView(order, null);
  return view;
}

/** Errores de las specs 008 y 009 con los textos de la app. */
export const OrderErrors = {
  notFound: () =>
    new AppException(
      'NOT_FOUND',
      'No encontramos este pedido',
      HttpStatus.NOT_FOUND,
    ),
  proposalNotFound: () =>
    new AppException(
      'NOT_FOUND',
      'No encontramos esta propuesta',
      HttpStatus.NOT_FOUND,
    ),
  /** CA-5, CA-9, CA-10 */
  proposalClosed: (proposal: ProposalView) =>
    new AppException(
      'PROPOSAL_CLOSED',
      proposal.status === 'expired'
        ? 'Esta propuesta venció. Pídele al agente una nueva.'
        : 'Esta propuesta ya no se puede confirmar.',
      HttpStatus.CONFLICT,
      { proposal },
    ),
  /** CA-7 */
  proposalChanged: (proposal: ProposalView) =>
    new AppException(
      'PROPOSAL_CHANGED',
      proposal.status === 'void'
        ? 'Ninguno de los productos sigue disponible. Pídele al agente una nueva propuesta.'
        : 'La propuesta cambió. Revísala y vuelve a confirmar.',
      HttpStatus.CONFLICT,
      { proposal },
    ),
  /** CA-20 */
  agentNotTakingOrders: () =>
    new AppException(
      'AGENT_NOT_TAKING_ORDERS',
      'Este agente ya no toma pedidos.',
      HttpStatus.CONFLICT,
    ),
  /** Spec 009: filtro por un agente que no existe o es de otro admin. */
  agentNotFound: () =>
    new AppException(
      'NOT_FOUND',
      'No encontramos este agente',
      HttpStatus.NOT_FOUND,
    ),
  /** Spec 009 (CA-10, CA-13c): el pedido ya cambió; se responde el actual. */
  statusChanged: (order: BusinessOrderView) =>
    new AppException(
      'ORDER_STATUS_CHANGED',
      `Este pedido ya está ${ORDER_STATUS_LABELS[order.status.toUpperCase() as OrderStatus]}.`,
      HttpStatus.CONFLICT,
      { order },
    ),
  /** RN-8.6 */
  pendingLimit: (max: number) =>
    new AppException(
      'PENDING_LIMIT',
      `Ya tienes ${max} pedidos pendientes con este negocio. Espera a que los atiendan para hacer otro.`,
      HttpStatus.CONFLICT,
      { max },
    ),
};
