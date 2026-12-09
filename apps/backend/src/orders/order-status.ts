import type { Order, OrderStatus } from '../generated/prisma/client.js';

/**
 * Spec 009 (RN-9.1, RN-9.2, ADR-0011): el ciclo del pedido. Solo se avanza al siguiente estado;
 * Entregado y Cancelado son finales; se cancela solo desde Pendiente o Confirmado.
 */
export const NEXT_STATUS: Partial<Record<OrderStatus, OrderStatus>> = {
  PENDING: 'CONFIRMED',
  CONFIRMED: 'SHIPPED',
  SHIPPED: 'DELIVERED',
};

export const nextStatus = (status: OrderStatus): OrderStatus | null =>
  NEXT_STATUS[status] ?? null;

export const canCancel = (status: OrderStatus): boolean =>
  status === 'PENDING' || status === 'CONFIRMED';

/** La columna con la fecha de cada estado (Pendiente usa `createdAt`). */
const DATE_FIELD = {
  CONFIRMED: 'confirmedAt',
  SHIPPED: 'shippedAt',
  DELIVERED: 'deliveredAt',
  CANCELLED: 'cancelledAt',
} as const satisfies Partial<Record<OrderStatus, keyof Order>>;

type DatedStatus = keyof typeof DATE_FIELD;

/** Los datos que guarda un cambio de estado: el estado y su fecha (RN-9.3). */
export function transitionData(
  to: DatedStatus,
  now: Date = new Date(),
): { status: OrderStatus } & Partial<
  Record<(typeof DATE_FIELD)[DatedStatus], Date>
> {
  return { status: to, [DATE_FIELD[to]]: now };
}

export interface StatusChange {
  status: Lowercase<OrderStatus>;
  at: Date;
}

type HistorySource = Pick<
  Order,
  'createdAt' | 'confirmedAt' | 'shippedAt' | 'deliveredAt' | 'cancelledAt'
>;

/** CA-7: cuándo pasó a cada estado, en orden. */
export function statusHistory(order: HistorySource): StatusChange[] {
  const history: StatusChange[] = [{ status: 'pending', at: order.createdAt }];
  for (const [status, field] of Object.entries(DATE_FIELD) as [
    DatedStatus,
    (typeof DATE_FIELD)[DatedStatus],
  ][]) {
    const at = order[field];
    if (at)
      history.push({
        status: status.toLowerCase() as Lowercase<OrderStatus>,
        at,
      });
  }
  return history.sort((a, b) => a.at.getTime() - b.at.getTime());
}

/** Fecha del último cambio de estado. */
export const lastChangeAt = (order: HistorySource): Date =>
  statusHistory(order).at(-1)!.at;
