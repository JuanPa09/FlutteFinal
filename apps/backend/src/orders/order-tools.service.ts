import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { loadAgentCatalog } from '../agents/products/agent-catalog.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import type { Prisma } from '../generated/prisma/client.js';
import type {
  AgentToolContext,
  ToolOutcome,
} from '../mcp/agent-tool-context.js';
import {
  buildProposal,
  formatMoney,
  MAX_PENDING_ORDERS,
  orderNumberLabel,
  parseOrderNumber,
  PROPOSAL_TTL_MS,
  RequestedItem,
} from './order-rules.js';
import { lastChangeAt } from './order-status.js';
import {
  ORDER_STATUS_LABELS,
  proposalInclude,
  ProposalView,
  toProposalView,
  withSubtotals,
} from './orders.types.js';

const error = (text: string): ToolOutcome => ({ text, isError: true });

/**
 * Herramientas de pedidos del agente (spec 008, plan §4.2, §4.3). Ninguna crea pedidos: solo
 * el consumidor, al confirmar en la app (CA-12, ADR-0010).
 */
@Injectable()
export class OrderToolsService {
  constructor(private readonly prisma: PrismaService) {}

  /** CA-19, CA-20: de Ventas, con catálogo y moneda; Publicado salvo en la prueba del admin. */
  async canTakeOrders(context: AgentToolContext): Promise<boolean> {
    if (context.kind === 'external') return false;
    const agent = await this.prisma.agent.findUnique({
      where: { id: context.agentId },
      select: { status: true },
    });
    if (!agent) return false;
    if (context.kind === 'chat' && agent.status !== 'PUBLISHED') return false;
    const catalog = await loadAgentCatalog(this.prisma, context.agentId);
    return (catalog?.items.length ?? 0) > 0 && catalog?.currency != null;
  }

  /** CA-1, CA-3 a CA-5, RN-8.6 */
  async propose(
    context: AgentToolContext,
    requested: RequestedItem[],
  ): Promise<ToolOutcome> {
    if (context.kind === 'external') return error('Herramienta no disponible');
    const catalog = await loadAgentCatalog(this.prisma, context.agentId);
    if (!catalog?.currency) {
      return error('Este agente no puede tomar pedidos en este momento.');
    }
    const built = buildProposal(catalog.items, requested);
    if (!built.ok) {
      return error(
        `No se pudo armar la propuesta: ${built.problems.join('; ')}.`,
      );
    }
    const currency = catalog.currency;

    let view: ProposalView;
    if (context.kind === 'test') {
      // CA-21: se ve igual, pero no se guarda ni se puede confirmar.
      view = {
        id: `test-${randomUUID()}`,
        status: 'open',
        items: withSubtotals(built.lines),
        currency,
        total: built.total,
        expiresAt: new Date(Date.now() + PROPOSAL_TTL_MS),
        changeNote: null,
        orderId: null,
        orderNumber: null,
        test: true,
      };
    } else {
      const pending = await this.prisma.order.count({
        where: {
          consumerId: context.consumerId,
          agentId: context.agentId,
          status: 'PENDING',
        },
      });
      if (pending >= MAX_PENDING_ORDERS) {
        return error(
          `El consumidor ya tiene ${MAX_PENDING_ORDERS} pedidos pendientes con este negocio: ` +
            'explícale que espere a que los atiendan antes de hacer otro.',
        );
      }
      const row = await this.prisma.$transaction(async (tx) => {
        // Una propuesta abierta por conversación: la nueva reemplaza a la anterior (CA-5).
        await tx.$queryRaw`SELECT id FROM conversations WHERE id = ${context.conversationId} FOR UPDATE`;
        await tx.orderProposal.updateMany({
          where: { conversationId: context.conversationId, status: 'OPEN' },
          data: { status: 'REPLACED' },
        });
        return tx.orderProposal.create({
          data: {
            conversationId: context.conversationId,
            replyId: context.replyId,
            agentId: context.agentId,
            consumerId: context.consumerId,
            items: built.lines as unknown as Prisma.InputJsonValue,
            currency,
            total: built.total,
            expiresAt: new Date(Date.now() + PROPOSAL_TTL_MS),
          },
          include: proposalInclude,
        });
      });
      view = toProposalView(row);
    }
    context.onProposal?.(view);

    const lines = built.lines
      .map(
        (l) =>
          `${l.quantity} × ${l.name} (${formatMoney(l.unitPrice, currency)} c/u)`,
      )
      .join(', ');
    return {
      text:
        `Propuesta lista: ${lines}. Total ${formatMoney(built.total, currency)}. ` +
        'La app se la muestra al consumidor con el botón "Confirmar pedido". El pedido todavía NO existe: ' +
        'solo se crea cuando el consumidor lo confirma en la app. No digas que está hecho ni confirmado.',
      isError: false,
    };
  }

  /** CA-17, CA-18: solo los pedidos de este consumidor con este agente. */
  async status(
    context: AgentToolContext,
    orderNumber?: string,
  ): Promise<ToolOutcome> {
    if (context.kind !== 'chat') {
      return {
        text: 'En la conversación de prueba no hay pedidos.',
        isError: false,
      };
    }
    const where = {
      consumerId: context.consumerId,
      agentId: context.agentId,
    };
    let orders;
    if (orderNumber?.trim()) {
      const number = parseOrderNumber(orderNumber);
      orders = number
        ? await this.prisma.order.findMany({
            where: { ...where, number },
            include: { items: { orderBy: { position: 'asc' } } },
          })
        : [];
      if (orders.length === 0) return error('No encontramos ese pedido.');
    } else {
      orders = await this.prisma.order.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        take: 10,
        include: { items: { orderBy: { position: 'asc' } } },
      });
      if (orders.length === 0) {
        return {
          text: 'El consumidor no tiene pedidos con este negocio.',
          isError: false,
        };
      }
    }
    return {
      text: JSON.stringify(
        orders.map((o) => ({
          number: orderNumberLabel(o.number),
          date: o.createdAt.toISOString().slice(0, 10),
          status: ORDER_STATUS_LABELS[o.status],
          // Spec 009: cuándo cambió por última vez y, si se canceló, el motivo del negocio.
          statusSince: lastChangeAt(o).toISOString().slice(0, 10),
          ...(o.status === 'CANCELLED' && { cancelReason: o.cancelReason }),
          total: formatMoney(o.total.toFixed(2), o.currency),
          items: o.items.map((i) => `${i.quantity} × ${i.name}`),
        })),
      ),
      isError: false,
    };
  }
}
