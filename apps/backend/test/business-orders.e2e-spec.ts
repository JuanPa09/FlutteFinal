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

  const post = (path: string, body: object, token = admin) =>
    ctx.http().post(path).set('Authorization', `Bearer ${token}`).send(body);
  const advance = (id: string, from: string, token = admin) =>
    post(`/business/orders/${id}/advance`, { from }, token);
  const cancel = (id: string, from: string, reason: string, token = admin) =>
    post(`/business/orders/${id}/cancel`, { from, reason }, token);

  describe('avanzar (CA-8 a CA-10, CA-12)', () => {
    it('CA-8, RN-9.3: Pendiente → Confirmado → Enviado → Entregado, con la fecha de cada uno', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      for (const [from, to] of [
        ['pending', 'confirmed'],
        ['confirmed', 'shipped'],
        ['shipped', 'delivered'],
      ]) {
        const { body } = await advance(id, from).expect(200);
        expect(body.status).toBe(to);
        expect(body.history.at(-1).status).toBe(to);
      }
      const saved = await ctx.prisma.order.findUniqueOrThrow({ where: { id } });
      expect(saved.confirmedAt).not.toBeNull();
      expect(saved.shippedAt).not.toBeNull();
      expect(saved.deliveredAt).not.toBeNull();
      // RN-9.2: Entregado es final.
      const { body } = await advance(id, 'delivered').expect(409);
      expect(body.code).toBe('ORDER_STATUS_CHANGED');
      expect(body.details.order.status).toBe('delivered');
    });

    it('CA-10: repetir la misma acción no avanza dos veces', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      await advance(id, 'pending').expect(200);
      const { body } = await advance(id, 'pending').expect(200);
      expect(body.status).toBe('confirmed');
    });

    it('CA-10: un estado viejo no salta ni retrocede → 409 con el pedido actual', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId, {
        status: 'SHIPPED',
        confirmedAt: minutesAgo(2),
        shippedAt: minutesAgo(1),
      });
      const { body } = await advance(id, 'pending').expect(409);
      expect(body.code).toBe('ORDER_STATUS_CHANGED');
      expect(body.message).toBe('Este pedido ya está Enviado.');
      expect(body.details.order).toMatchObject({ id, status: 'shipped' });
      const saved = await ctx.prisma.order.findUniqueOrThrow({ where: { id } });
      expect(saved.status).toBe('SHIPPED');
    });

    it('CA-10: varios avances a la vez desde el mismo estado → un solo Confirmado', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      const responses = await Promise.all(
        Array.from({ length: 8 }, () => advance(id, 'pending')),
      );
      expect(responses.map((r) => r.status)).toEqual(Array(8).fill(200));
      expect(new Set(responses.map((r) => r.body.status))).toEqual(
        new Set(['confirmed']),
      );
    });

    it('ADR-0011: avanzar y cancelar a la vez → gana uno solo, sin mezclar estados', async () => {
      for (let round = 0; round < 3; round++) {
        const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
        const responses = await Promise.all(
          Array.from({ length: 8 }, (_, i) =>
            i % 2 ? advance(id, 'pending') : cancel(id, 'pending', 'Agotado'),
          ),
        );
        const saved = await ctx.prisma.order.findUniqueOrThrow({
          where: { id },
        });
        // Nunca las dos fechas: o se confirmó o se canceló.
        expect(saved.confirmedAt === null || saved.cancelledAt === null).toBe(
          true,
        );
        for (const r of responses) {
          const status =
            r.status === 200 ? r.body.status : r.body.details.order.status;
          expect(status).toBe(saved.status.toLowerCase());
        }
      }
    });

    it('CA-12: se avanza aunque el agente esté despublicado o sea Informativo', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'DRAFT', typeOverride: 'INFORMATIVE' },
      });
      await advance(id, 'pending').expect(200);
    });

    it('CA-15: el pedido de otro admin no se avanza ni se cancela', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, foreignAgentId);
      await advance(id, 'pending').expect(404);
      await cancel(id, 'pending', 'No').expect(404);
      await advance(id, 'pending', consumer).expect(403);
      const saved = await ctx.prisma.order.findUniqueOrThrow({ where: { id } });
      expect(saved.status).toBe('PENDING');
    });

    it('un estado inválido → 400', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      await advance(id, 'lost').expect(400);
      await post(`/business/orders/${id}/advance`, {}).expect(400);
    });
  });

  describe('cancelar (CA-13, CA-13c)', () => {
    it.each(['pending', 'confirmed'])(
      'CA-13: desde %s, con motivo; queda final',
      async (from) => {
        const { id } = await seedOrder(ctx.prisma, consumerId, agentId, {
          status: from.toUpperCase() as 'PENDING' | 'CONFIRMED',
        });
        const { body } = await cancel(
          id,
          from,
          '  Se agotó la vela de lavanda  ',
        ).expect(200);
        expect(body).toMatchObject({
          status: 'cancelled',
          cancelReason: 'Se agotó la vela de lavanda',
        });
        expect(body.history.at(-1).status).toBe('cancelled');
        // Repetir responde lo mismo; avanzar ya no se puede.
        await cancel(id, from, 'Otra vez').expect(200);
        const saved = await ctx.prisma.order.findUniqueOrThrow({
          where: { id },
        });
        expect(saved.cancelReason).toBe('Se agotó la vela de lavanda');
        await advance(id, 'cancelled').expect(409);
        await advance(id, from).expect(409);
      },
    );

    it('CA-13c: un pedido Enviado no se cancela → 409', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId, {
        status: 'SHIPPED',
      });
      const { body } = await cancel(id, 'confirmed', 'Agotado').expect(409);
      expect(body.details.order.status).toBe('shipped');
      await cancel(id, 'shipped', 'Agotado').expect(409);
    });

    it.each([
      ['vacío', '   '],
      ['de más de 300 caracteres', 'x'.repeat(301)],
    ])('CA-13: motivo %s → 400', async (_, reason) => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      const { body } = await cancel(id, 'pending', reason).expect(400);
      expect(body.code).toBe('VALIDATION_ERROR');
    });
  });

  it('RN-9.6: confirmar o cancelar libera el límite de 10 pendientes', async () => {
    const orders = [];
    for (let i = 0; i < 10; i++) {
      orders.push(await seedOrder(ctx.prisma, consumerId, agentId));
    }
    const conversation = await ctx.prisma.conversation.create({
      data: { consumerId, agentId },
    });
    const reply = await ctx.prisma.chatMessage.create({
      data: {
        conversationId: conversation.id,
        role: 'ASSISTANT',
        text: 'Listo',
      },
    });
    const proposal = () =>
      ctx.prisma.orderProposal.create({
        data: {
          conversationId: conversation.id,
          replyId: reply.id,
          agentId,
          consumerId,
          items: [
            {
              productKey: 'vela de lavanda',
              name: 'Vela de lavanda',
              quantity: 1,
              unitPrice: '45.00',
            },
          ],
          currency: 'GTQ',
          total: '45.00',
          expiresAt: new Date(Date.now() + 3600_000),
        },
      });
    const confirm = async () =>
      post(
        '/orders',
        {
          proposalId: (await proposal()).id,
          phone: '5555-1234',
          address: 'Zona 1',
        },
        consumer,
      );
    expect((await (await confirm()).body).code).toBe('PENDING_LIMIT');
    await cancel(orders[0].id, 'pending', 'Agotado').expect(200);
    expect((await confirm()).status).toBe(201);
    await advance(orders[1].id, 'pending').expect(200);
    expect((await confirm()).status).toBe(201);
  });

  describe('el consumidor y el agente (CA-11, CA-13b, CA-14)', () => {
    it('CA-11, CA-13b, CA-7: el consumidor ve el estado, el historial y el motivo', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      await advance(id, 'pending').expect(200);
      let { body } = await get(`/orders/${id}`, consumer).expect(200);
      expect(body.status).toBe('confirmed');
      expect(body.history.map((h: { status: string }) => h.status)).toEqual([
        'pending',
        'confirmed',
      ]);
      expect(body.cancelReason).toBeNull();

      await cancel(id, 'confirmed', 'Se agotó la vela de lavanda').expect(200);
      ({ body } = await get(`/orders/${id}`, consumer).expect(200));
      expect(body).toMatchObject({
        status: 'cancelled',
        cancelReason: 'Se agotó la vela de lavanda',
      });
      expect(body.history.at(-1).status).toBe('cancelled');
      const list = await get('/orders', consumer).expect(200);
      expect(list.body.orders[0].status).toBe('cancelled');
    });

    it('CA-14: el agente informa cuántos pedidos sin entregar tiene', async () => {
      await seedOrder(ctx.prisma, consumerId, agentId);
      await seedOrder(ctx.prisma, consumerId, agentId, { status: 'CONFIRMED' });
      await seedOrder(ctx.prisma, consumerId, agentId, { status: 'SHIPPED' });
      await seedOrder(ctx.prisma, consumerId, agentId, { status: 'DELIVERED' });
      await seedOrder(ctx.prisma, consumerId, agentId, {
        status: 'CANCELLED',
      });
      const { body } = await get(`/agents/${agentId}`).expect(200);
      expect(body.undeliveredOrders).toBe(3);
      const empty = await get(`/agents/${secondAgentId}`).expect(200);
      expect(empty.body.undeliveredOrders).toBe(0);
    });

    it('CA-14: al eliminar el agente, sus pedidos siguen visibles y se pueden avanzar', async () => {
      const { id } = await seedOrder(ctx.prisma, consumerId, agentId);
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'DRAFT' },
      });
      await ctx
        .http()
        .delete(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(204);

      const { body } = await get('/business/orders').expect(200);
      expect(body.orders).toHaveLength(1);
      expect(body.orders[0]).toMatchObject({
        id,
        agentId: null,
        agentName: 'Velas',
      });
      expect(
        (await get('/business/orders/pending-count').expect(200)).body,
      ).toEqual({ pending: 1 });
      await advance(id, 'pending').expect(200);
      // El filtro por un agente eliminado ya no aplica.
      await get(`/business/orders?agentId=${agentId}`).expect(404);
      // El consumidor también lo sigue viendo.
      await get(`/orders/${id}`, consumer).expect(200);
    });
  });
});
