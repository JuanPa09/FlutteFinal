import { seedAgent } from './catalog-helpers.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';
import { seedOrder } from './order-helpers.js';

/** Spec 009, plan §5.1: los pedidos del admin (ADR-0011). */
describe('Pedidos del admin (e2e)', () => {
  let ctx: TestContext;
  let admin: string;
  let other: string;
  let consumer: string;
  let consumerId: string;
  let agentId: string;
  let secondAgentId: string;
  let foreignAgentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    other = await tokenFor(ctx, secondAdmin);
    consumer = await tokenFor(ctx, validConsumer);
    consumerId = (
      await ctx.prisma.user.findUniqueOrThrow({
        where: { email: validConsumer.email },
      })
    ).id;
    const products = [{ name: 'Vela de lavanda', price: '45.00' }];
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Velas',
      detectedCurrency: 'GTQ',
      products,
    });
    secondAgentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones',
      detectedCurrency: 'GTQ',
      products,
    });
    foreignAgentId = await seedAgent(ctx.prisma, secondAdmin.email, {
      name: 'Ajena',
      detectedCurrency: 'GTQ',
      products,
    });
  });

  const get = (path: string, token = admin) =>
    ctx.http().get(path).set('Authorization', `Bearer ${token}`);

  const minutesAgo = (m: number) => new Date(Date.now() - m * 60_000);

  describe('lista (CA-1, CA-2, CA-4)', () => {
    it('CA-1: los pedidos de todos sus agentes, del más reciente al más antiguo, de a 20', async () => {
      const ids: string[] = [];
      for (let i = 0; i < 22; i++) {
        const order = await seedOrder(
          ctx.prisma,
          consumerId,
          i % 2 ? agentId : secondAgentId,
          { createdAt: minutesAgo(22 - i), customerName: `Cliente ${i}` },
        );
        ids.push(order.id);
      }
      await seedOrder(ctx.prisma, consumerId, foreignAgentId);

      const first = await get('/business/orders').expect(200);
      expect(first.body.orders).toHaveLength(20);
      expect(first.body.orders[0]).toMatchObject({
        id: ids[21],
        number: expect.stringMatching(/^P-\d{6}$/),
        agentId,
        agentName: 'Velas',
        customerName: 'Cliente 21',
        total: '90.00',
        currency: 'GTQ',
        status: 'pending',
      });
      expect(first.body.nextCursor).toBe(ids[2]);

      const second = await get(
        `/business/orders?before=${first.body.nextCursor}`,
      ).expect(200);
      expect(second.body.orders.map((o: { id: string }) => o.id)).toEqual([
        ids[1],
        ids[0],
      ]);
      expect(second.body.nextCursor).toBeNull();
    });

    it('CA-2: filtra por estado y por agente', async () => {
      await seedOrder(ctx.prisma, consumerId, agentId);
      await seedOrder(ctx.prisma, consumerId, agentId, {
        status: 'SHIPPED',
      });
      await seedOrder(ctx.prisma, consumerId, secondAgentId);
      await seedOrder(ctx.prisma, consumerId, secondAgentId, {
        status: 'CANCELLED',
        cancelReason: 'Agotado',
      });

      const pending = await get('/business/orders?status=pending').expect(200);
      expect(pending.body.orders).toHaveLength(2);
      const byAgent = await get(`/business/orders?agentId=${agentId}`).expect(
        200,
      );
      expect(byAgent.body.orders).toHaveLength(2);
      const both = await get(
        `/business/orders?agentId=${secondAgentId}&status=cancelled`,
      ).expect(200);
      expect(both.body.orders).toHaveLength(1);
      expect(both.body.orders[0].status).toBe('cancelled');
    });

    it('CA-4: sin pedidos, lista vacía', async () => {
      const { body } = await get('/business/orders').expect(200);
      expect(body).toEqual({ orders: [], nextCursor: null });
    });

    it.each([
      ['un estado inválido', '?status=lost'],
      ['un agente que no es un uuid', '?agentId=123'],
      ['un cursor que no es un uuid', '?before=123'],
    ])('%s → 400', async (_, query) => {
      const { body } = await get(`/business/orders${query}`).expect(400);
      expect(body.code).toBe('VALIDATION_ERROR');
    });

    it('CA-15: filtrar por un agente ajeno o usar un cursor ajeno → 404', async () => {
      await get(`/business/orders?agentId=${foreignAgentId}`).expect(404);
      const foreign = await seedOrder(ctx.prisma, consumerId, foreignAgentId);
      await get(`/business/orders?before=${foreign.id}`).expect(404);
    });
  });

  it('CA-3: cuenta los Pendientes de todos sus agentes', async () => {
    await seedOrder(ctx.prisma, consumerId, agentId);
    await seedOrder(ctx.prisma, consumerId, secondAgentId);
    await seedOrder(ctx.prisma, consumerId, agentId, { status: 'CONFIRMED' });
    await seedOrder(ctx.prisma, consumerId, foreignAgentId);
    const { body } = await get('/business/orders/pending-count').expect(200);
    expect(body).toEqual({ pending: 2 });
    expect(
      (await get('/business/orders/pending-count', other).expect(200)).body,
    ).toEqual({ pending: 1 });
  });

  describe('detalle (CA-5, CA-7)', () => {
    it('CA-5: todo tal como se confirmó, con los datos de entrega', async () => {
      const order = await seedOrder(ctx.prisma, consumerId, agentId, {
        customerName: 'Ana Pérez',
        phone: '+502 5555-1234',
        address: 'Zona 10',
        note: 'Tocar el timbre',
      });
      const { body } = await get(`/business/orders/${order.id}`).expect(200);
      expect(body).toMatchObject({
        id: order.id,
        agentName: 'Velas',
        status: 'pending',
        total: '90.00',
        customerName: 'Ana Pérez',
        phone: '+502 5555-1234',
        address: 'Zona 10',
        note: 'Tocar el timbre',
        cancelReason: null,
        items: [
          {
            name: 'Vela de lavanda',
            quantity: 2,
            unitPrice: '45.00',
            subtotal: '90.00',
          },
        ],
      });
      expect(body).not.toHaveProperty('fallbackContact');
    });

    it('CA-7: el historial con la fecha de cada estado y el motivo', async () => {
      const order = await seedOrder(ctx.prisma, consumerId, agentId, {
        createdAt: minutesAgo(10),
        confirmedAt: minutesAgo(5),
        cancelledAt: minutesAgo(1),
        status: 'CANCELLED',
        cancelReason: 'Se agotó la vela de lavanda',
      });
      const { body } = await get(`/business/orders/${order.id}`).expect(200);
      expect(body.history.map((h: { status: string }) => h.status)).toEqual([
        'pending',
        'confirmed',
        'cancelled',
      ]);
      expect(body.cancelReason).toBe('Se agotó la vela de lavanda');
    });
  });

  describe('privacidad (CA-15)', () => {
    it('el pedido de otro admin no existe; un id inválido tampoco', async () => {
      const foreign = await seedOrder(ctx.prisma, consumerId, foreignAgentId);
      const { body } = await get(`/business/orders/${foreign.id}`).expect(404);
      expect(body.code).toBe('NOT_FOUND');
      await get('/business/orders/123').expect(404);
      expect(
        (await get('/business/orders', other).expect(200)).body.orders,
      ).toHaveLength(1);
    });

    it('un consumidor → 403; sin sesión → 401', async () => {
      await get('/business/orders', consumer).expect(403);
      await get('/business/orders/pending-count', consumer).expect(403);
      await ctx.http().get('/business/orders').expect(401);
    });
  });
});
