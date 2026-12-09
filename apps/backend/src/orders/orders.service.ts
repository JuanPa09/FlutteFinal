import { Injectable } from '@nestjs/common';
import { loadAgentCatalog } from '../agents/products/agent-catalog.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import type { Prisma } from '../generated/prisma/client.js';
import { ConfirmOrderDto } from './dto/orders.dto.js';
import {
  MAX_PENDING_ORDERS,
  ProposalLine,
  revalidate,
  subtotalOf,
} from './order-rules.js';
import {
  OrderErrors,
  OrderSummaryView,
  OrderView,
  proposalInclude,
  ProposalView,
  toOrderSummary,
  toOrderView,
  toProposalView,
} from './orders.types.js';

/** CA-13 */
export const ORDERS_PAGE_SIZE = 20;

type ConfirmResult =
  | { kind: 'created'; orderId: string }
  | { kind: 'changed'; proposal: ProposalView };

/** Spec 008, plan §5: pedidos del consumidor. Cada uno ve solo lo suyo (CA-22). */
@Injectable()
export class OrdersService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * CA-6 a CA-8, CA-20, RN-8.6 (ADR-0010). Bloquea la propuesta: dos confirmaciones a la vez
   * crean un solo pedido. Si algo cambió, guarda la propuesta actualizada y responde 409.
   */
  async confirm(consumerId: string, dto: ConfirmOrderDto): Promise<OrderView> {
    const result = await this.prisma.$transaction(
      async (tx): Promise<ConfirmResult> => {
        await tx.$queryRaw`SELECT id FROM order_proposals WHERE id = ${dto.proposalId} FOR UPDATE`;
        const proposal = await tx.orderProposal.findUnique({
          where: { id: dto.proposalId },
          include: proposalInclude,
        });
        if (!proposal || proposal.consumerId !== consumerId) {
          throw OrderErrors.proposalNotFound();
        }
        // CA-8: ya confirmada → el mismo pedido.
        if (proposal.status === 'CONFIRMED' && proposal.order) {
          return { kind: 'created', orderId: proposal.order.id };
        }
        const view = toProposalView(proposal);
        if (view.status !== 'open') throw OrderErrors.proposalClosed(view);

        const agent = await tx.agent.findUnique({
          where: { id: proposal.agentId },
          select: {
            status: true,
            name: true,
            ownerId: true,
            owner: { select: { businessName: true } },
          },
        });
        const catalog = await loadAgentCatalog(tx, proposal.agentId);
        if (agent?.status !== 'PUBLISHED' || !catalog?.currency) {
          throw OrderErrors.agentNotTakingOrders();
        }
        const pending = await tx.order.count({
          where: { consumerId, agentId: proposal.agentId, status: 'PENDING' },
        });
        if (pending >= MAX_PENDING_ORDERS) {
          throw OrderErrors.pendingLimit(MAX_PENDING_ORDERS);
        }

        // CA-7: nunca un precio distinto del que vio el consumidor.
        const lines = proposal.items as unknown as ProposalLine[];
        const check = revalidate(lines, catalog.items, catalog.currency);
        if (catalog.currency !== proposal.currency) {
          check.changes.push(
            `La moneda cambió de ${proposal.currency} a ${catalog.currency}.`,
          );
        }
        if (check.changes.length > 0) {
          const updated = await tx.orderProposal.update({
            where: { id: proposal.id },
            data: {
              items: check.lines as unknown as Prisma.InputJsonValue,
              total: check.total,
              currency: catalog.currency,
              changeNote: check.changes.join(' '),
              status: check.lines.length > 0 ? 'OPEN' : 'VOID',
            },
            include: proposalInclude,
          });
          return { kind: 'changed', proposal: toProposalView(updated) };
        }

        const consumer = await tx.user.findUniqueOrThrow({
          where: { id: consumerId },
          select: { fullName: true },
        });
        const order = await tx.order.create({
          data: {
            consumerId,
            agentId: proposal.agentId,
            // Spec 009 (ADR-0011): el admin sigue viendo el pedido si elimina el agente.
            ownerId: agent.ownerId,
            agentName: agent.name,
            businessName: agent.owner.businessName ?? '',
            proposalId: proposal.id,
            currency: proposal.currency,
            total: proposal.total,
            customerName: consumer.fullName,
            phone: dto.phone,
            address: dto.address,
            note: dto.note || null,
            items: {
              create: lines.map((line, position) => ({
                position,
                productKey: line.productKey,
                name: line.name,
                quantity: line.quantity,
                unitPrice: line.unitPrice,
                subtotal: subtotalOf(line),
              })),
            },
          },
        });
        await tx.orderProposal.update({
          where: { id: proposal.id },
          data: { status: 'CONFIRMED', changeNote: null },
        });
        return { kind: 'created', orderId: order.id };
      },
    );
    // El 409 va fuera de la transacción: la propuesta actualizada queda guardada.
    if (result.kind === 'changed') {
      throw OrderErrors.proposalChanged(result.proposal);
    }
    return this.get(consumerId, result.orderId);
  }

  /** CA-10. Idempotente. */
  async discard(consumerId: string, proposalId: string): Promise<ProposalView> {
    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM order_proposals WHERE id = ${proposalId} FOR UPDATE`;
      const proposal = await tx.orderProposal.findUnique({
        where: { id: proposalId },
        include: proposalInclude,
      });
      if (!proposal || proposal.consumerId !== consumerId) {
        throw OrderErrors.proposalNotFound();
      }
      const view = toProposalView(proposal);
      if (view.status === 'discarded') return view;
      if (view.status !== 'open') throw OrderErrors.proposalClosed(view);
      return toProposalView(
        await tx.orderProposal.update({
          where: { id: proposalId },
          data: { status: 'DISCARDED' },
          include: proposalInclude,
        }),
      );
    });
  }

  /** CA-13, CA-15: del más reciente al más antiguo, de a 20. */
  async list(
    consumerId: string,
    before?: string,
  ): Promise<{ orders: OrderSummaryView[]; nextCursor: string | null }> {
    if (before) {
      const cursor = await this.prisma.order.findFirst({
        where: { id: before, consumerId },
        select: { id: true },
      });
      if (!cursor) throw OrderErrors.notFound();
    }
    const rows = await this.prisma.order.findMany({
      where: { consumerId },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: ORDERS_PAGE_SIZE + 1,
      ...(before && { cursor: { id: before }, skip: 1 }),
    });
    const page = rows.slice(0, ORDERS_PAGE_SIZE);
    return {
      orders: page.map(toOrderSummary),
      nextCursor:
        rows.length > ORDERS_PAGE_SIZE ? (page.at(-1)?.id ?? null) : null,
    };
  }

  /** CA-14, CA-16 */
  async get(consumerId: string, orderId: string): Promise<OrderView> {
    const order = await this.prisma.order.findFirst({
      where: { id: orderId, consumerId },
      include: {
        items: { orderBy: { position: 'asc' } },
        agent: { select: { fallbackContact: true } },
      },
    });
    if (!order) throw OrderErrors.notFound();
    return toOrderView(order, order.agent?.fallbackContact ?? null);
  }

  /** CA-6: los datos del último pedido, para no escribirlos de nuevo. */
  async deliveryDefaults(
    consumerId: string,
  ): Promise<{ phone: string | null; address: string | null }> {
    const last = await this.prisma.order.findFirst({
      where: { consumerId },
      orderBy: { createdAt: 'desc' },
      select: { phone: true, address: true },
    });
    return { phone: last?.phone ?? null, address: last?.address ?? null };
  }
}
