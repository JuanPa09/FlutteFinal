import { Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import type { OrderStatus, Prisma } from '../generated/prisma/client.js';
import type { OrderStatusValue } from './dto/orders.dto.js';
import {
  BusinessOrderSummaryView,
  BusinessOrderView,
  OrderErrors,
  toBusinessOrderSummary,
  toBusinessOrderView,
} from './orders.types.js';
import { ORDERS_PAGE_SIZE } from './orders.service.js';

export interface BusinessOrdersFilter {
  status?: OrderStatusValue;
  agentId?: string;
  before?: string;
}

/**
 * Spec 009 (plan §5.1, ADR-0011): los pedidos de los agentes del admin. Todo se filtra por
 * `ownerId`, así los pedidos de un agente eliminado siguen visibles (CA-14) y los ajenos no
 * existen (CA-15).
 */
@Injectable()
export class BusinessOrdersService {
  constructor(private readonly prisma: PrismaService) {}

  /** CA-1, CA-2, CA-4: del más reciente al más antiguo, de a 20. */
  async list(
    ownerId: string,
    filter: BusinessOrdersFilter,
  ): Promise<{
    orders: BusinessOrderSummaryView[];
    nextCursor: string | null;
  }> {
    if (filter.agentId) {
      const agent = await this.prisma.agent.findFirst({
        where: { id: filter.agentId, ownerId },
        select: { id: true },
      });
      if (!agent) throw OrderErrors.agentNotFound();
    }
    const where: Prisma.OrderWhereInput = {
      ownerId,
      ...(filter.status && {
        status: filter.status.toUpperCase() as OrderStatus,
      }),
      ...(filter.agentId && { agentId: filter.agentId }),
    };
    if (filter.before) {
      const cursor = await this.prisma.order.findFirst({
        where: { id: filter.before, ownerId },
        select: { id: true },
      });
      if (!cursor) throw OrderErrors.notFound();
    }
    const rows = await this.prisma.order.findMany({
      where,
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: ORDERS_PAGE_SIZE + 1,
      ...(filter.before && { cursor: { id: filter.before }, skip: 1 }),
    });
    const page = rows.slice(0, ORDERS_PAGE_SIZE);
    return {
      orders: page.map(toBusinessOrderSummary),
      nextCursor:
        rows.length > ORDERS_PAGE_SIZE ? (page.at(-1)?.id ?? null) : null,
    };
  }

  /** CA-3 */
  async pendingCount(ownerId: string): Promise<{ pending: number }> {
    return {
      pending: await this.prisma.order.count({
        where: { ownerId, status: 'PENDING' },
      }),
    };
  }

  /** CA-5, CA-7 */
  async get(ownerId: string, orderId: string): Promise<BusinessOrderView> {
    const order = await this.prisma.order.findFirst({
      where: { id: orderId, ownerId },
      include: { items: { orderBy: { position: 'asc' } } },
    });
    if (!order) throw OrderErrors.notFound();
    return toBusinessOrderView(order);
  }
}
