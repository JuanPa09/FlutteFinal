import type { PrismaService } from '../src/core/prisma/prisma.service.js';
import type { Prisma } from '../src/generated/prisma/client.js';

/** El admin dueño de un agente: lo que el pedido guarda en `ownerId` (spec 009, ADR-0011). */
export async function ownerOf(
  prisma: PrismaService,
  agentId: string,
): Promise<string> {
  const agent = await prisma.agent.findUniqueOrThrow({
    where: { id: agentId },
    select: { ownerId: true },
  });
  return agent.ownerId;
}

/** Un pedido de 2 × Vela de lavanda (Q90,00), creado directo en la base. */
export async function seedOrder(
  prisma: PrismaService,
  consumerId: string,
  agentId: string,
  overrides: Partial<Prisma.OrderUncheckedCreateInput> = {},
) {
  return prisma.order.create({
    data: {
      consumerId,
      agentId,
      ownerId: await ownerOf(prisma, agentId),
      agentName: 'Velas',
      businessName: 'Tienda',
      currency: 'GTQ',
      total: '90.00',
      customerName: 'Ana',
      phone: '5555-1234',
      address: 'Zona 1',
      items: {
        create: [
          {
            position: 0,
            productKey: 'vela de lavanda',
            name: 'Vela de lavanda',
            quantity: 2,
            unitPrice: '45.00',
            subtotal: '90.00',
          },
        ],
      },
      ...overrides,
    },
  });
}
