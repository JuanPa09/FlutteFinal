import { seedAgent } from './catalog-helpers.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';
import { ownerOf } from './order-helpers.js';

/** Spec 008, plan §5: confirmar, descartar y consultar pedidos (ADR-0010). */
describe('Pedidos del consumidor (e2e)', () => {
  let ctx: TestContext;
  let consumer: string;
  let admin: string;
  let consumerId: string;
  let agentId: string;
  let conversationId: string;
  let replyId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    consumer = await tokenFor(ctx, validConsumer);
    consumerId = (
      await ctx.prisma.user.findUniqueOrThrow({
        where: { email: validConsumer.email },
      })
    ).id;
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Velas Aurora',
      detectedCurrency: 'GTQ',
      fallbackContact: 'WhatsApp 5555-1234',
      products: [
        { name: 'Vela de lavanda', price: '45.00' },
        { name: 'Vela de vainilla', price: '40.50' },
      ],
    });
    const conversation = await ctx.prisma.conversation.create({
      data: { consumerId, agentId },
    });
    conversationId = conversation.id;
    replyId = (
      await ctx.prisma.chatMessage.create({
        data: {
          conversationId,
          role: 'ASSISTANT',
          text: 'Te preparé la propuesta',
        },
      })
    ).id;
  });

  const lines = [
    {
      productKey: 'vela de lavanda',
      name: 'Vela de lavanda',
      quantity: 2,
      unitPrice: '45.00',
    },
    {
      productKey: 'vela de vainilla',
      name: 'Vela de vainilla',
      quantity: 1,
      unitPrice: '40.50',
    },
  ];

  const proposal = (overrides: Record<string, unknown> = {}) =>
    ctx.prisma.orderProposal.create({
      data: {
        conversationId,
        replyId,
        agentId,
        consumerId,
        items: lines,
        currency: 'GTQ',
        total: '130.50',
        expiresAt: new Date(Date.now() + 3600_000),
        ...overrides,
      },
    });

  const delivery = {
    phone: '+502 5555-1234',
    address: '  Zona 10, Ciudad de Guatemala  ',
    note: 'Tocar el timbre',
  };

  const confirm = (
    proposalId: string,
    body: object = delivery,
    token = consumer,
  ) =>
    ctx
      .http()
      .post('/orders')
      .set('Authorization', `Bearer ${token}`)
      .send({ proposalId, ...body });

  const auth = (req: ReturnType<ReturnType<TestContext['http']>['get']>) =>
    req.set('Authorization', `Bearer ${consumer}`);

  it('CA-6, RN-8.2, RN-8.7: confirmar crea el pedido Pendiente con una copia de lo confirmado', async () => {
    const { id } = await proposal();
    const { body } = await confirm(id).expect(201);
    expect(body).toMatchObject({
      number: expect.stringMatching(/^P-\d{6}$/),
      agentId,
      agentName: 'Velas Aurora',
      businessName: validAdmin.businessName,
      status: 'pending',
      currency: 'GTQ',
      total: '130.50',
      customerName: validConsumer.fullName,
      phone: '+502 5555-1234',
      address: 'Zona 10, Ciudad de Guatemala',
      note: 'Tocar el timbre',
      fallbackContact: 'WhatsApp 5555-1234',
      items: [
        {
          name: 'Vela de lavanda',
          quantity: 2,
          unitPrice: '45.00',
          subtotal: '90.00',
        },
        {
          name: 'Vela de vainilla',
          quantity: 1,
          unitPrice: '40.50',
          subtotal: '40.50',
        },
      ],
    });
    const saved = await ctx.prisma.orderProposal.findUniqueOrThrow({
      where: { id },
    });
    expect(saved.status).toBe('CONFIRMED');
    // Spec 009 (ADR-0011): el pedido guarda al admin dueño del agente.
    const order = await ctx.prisma.order.findUniqueOrThrow({
      where: { id: body.id },
    });
    expect(order.ownerId).toBe(await ownerOf(ctx.prisma, agentId));

    // RN-8.2: cambios posteriores del catálogo no tocan el pedido.
    await ctx.prisma.product.updateMany({ data: { price: '99.00' } });
    const again = await auth(ctx.http().get(`/orders/${body.id}`)).expect(200);
    expect(again.body.total).toBe('130.50');
  });

  it('CA-8: dos confirmaciones (también a la vez) crean un solo pedido', async () => {
    const { id } = await proposal();
    const results = await Promise.all([confirm(id), confirm(id), confirm(id)]);
    expect(results.map((r) => r.status)).toEqual([201, 201, 201]);
    expect(new Set(results.map((r) => r.body.id)).size).toBe(1);
    expect(await ctx.prisma.order.count()).toBe(1);
  });

  it.each([
    ['teléfono con pocos dígitos', { ...delivery, phone: '12345' }, 'phone'],
    ['teléfono con letras', { ...delivery, phone: '5555-abcd' }, 'phone'],
    [
      'teléfono con más de 20 dígitos',
      { ...delivery, phone: '1'.repeat(21) },
      'phone',
    ],
    ['dirección vacía', { ...delivery, address: '   ' }, 'address'],
    ['dirección larga', { ...delivery, address: 'a'.repeat(301) }, 'address'],
    ['nota larga', { ...delivery, note: 'a'.repeat(301) }, 'note'],
  ])('CA-6b: %s → 400 con el campo, sin crear nada', async (_, body, field) => {
    const { id } = await proposal();
    const res = await confirm(id, body).expect(400);
    expect(res.body.code).toBe('VALIDATION_ERROR');
    expect(Object.keys(res.body.details.fields)).toEqual([field]);
    expect(await ctx.prisma.order.count()).toBe(0);
  });

  it('CA-6: la nota es opcional', async () => {
    const { id } = await proposal();
    const { body } = await confirm(id, {
      phone: '5555 1234',
      address: 'Zona 1',
    }).expect(201);
    expect(body.note).toBeNull();
  });

  it('CA-7: si cambió un precio, no crea el pedido y devuelve la propuesta actualizada', async () => {
    const { id } = await proposal();
    await ctx.prisma.productCorrection.create({
      data: {
        agentId,
        nameKey: 'vela de lavanda',
        name: 'Vela de lavanda',
        price: '48.00',
        documentPrices: ['45.00'],
      },
    });
    const res = await confirm(id).expect(409);
    expect(res.body).toMatchObject({
      code: 'PROPOSAL_CHANGED',
      message: 'La propuesta cambió. Revísala y vuelve a confirmar.',
      details: {
        proposal: {
          id,
          status: 'open',
          total: '136.50',
          changeNote: 'El precio de Vela de lavanda cambió de Q45,00 a Q48,00.',
        },
      },
    });
    expect(await ctx.prisma.order.count()).toBe(0);

    // Al confirmar otra vez, con lo que ya vio, se crea con el precio nuevo.
    const { body } = await confirm(id).expect(201);
    expect(body.total).toBe('136.50');
  });

  it('CA-7: si un producto se retiró, lo quita; si no queda nada, la propuesta queda sin efecto', async () => {
    const { id } = await proposal();
    await ctx.prisma.productCorrection.create({
      data: {
        agentId,
        nameKey: 'vela de vainilla',
        name: 'Vela de vainilla',
        withdrawn: true,
      },
    });
    let res = await confirm(id).expect(409);
    expect(res.body.details.proposal).toMatchObject({
      status: 'open',
      total: '90.00',
      changeNote: 'Ya no está disponible: Vela de vainilla.',
    });
    expect(res.body.details.proposal.items).toHaveLength(1);

    await ctx.prisma.productCorrection.create({
      data: {
        agentId,
        nameKey: 'vela de lavanda',
        name: 'Vela de lavanda',
        withdrawn: true,
      },
    });
    // Para retirar el último producto hace falta que el agente siga siendo de Ventas: en la
    // base ya quedó (la regla de la 011 la aplica el endpoint del admin, no esta prueba).
    res = await confirm(id).expect(409);
    expect(res.body.message).toBe(
      'Ninguno de los productos sigue disponible. Pídele al agente una nueva propuesta.',
    );
    expect(res.body.details.proposal.status).toBe('void');
    await confirm(id).expect(409);
    expect(await ctx.prisma.order.count()).toBe(0);
  });

  it.each([
    [
      'descartada',
      { status: 'DISCARDED' },
      'discarded',
      'Esta propuesta ya no se puede confirmar.',
    ],
    [
      'reemplazada',
      { status: 'REPLACED' },
      'replaced',
      'Esta propuesta ya no se puede confirmar.',
    ],
    [
      'vencida',
      { expiresAt: new Date(Date.now() - 1000) },
      'expired',
      'Esta propuesta venció. Pídele al agente una nueva.',
    ],
  ])(
    'CA-5, CA-9, CA-10: una propuesta %s → 409',
    async (_, overrides, status, message) => {
      const { id } = await proposal(overrides);
      const res = await confirm(id).expect(409);
      expect(res.body).toMatchObject({
        code: 'PROPOSAL_CLOSED',
        message,
        details: { proposal: { status } },
      });
    },
  );

  it('CA-20: un agente despublicado o Informativo ya no toma pedidos', async () => {
    const { id } = await proposal();
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { status: 'DRAFT' },
    });
    expect((await confirm(id).expect(409)).body.code).toBe(
      'AGENT_NOT_TAKING_ORDERS',
    );
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { status: 'PUBLISHED', typeOverride: 'INFORMATIVE' },
    });
    expect((await confirm(id).expect(409)).body.code).toBe(
      'AGENT_NOT_TAKING_ORDERS',
    );
  });

  it('RN-8.6: con 10 pendientes no deja confirmar', async () => {
    for (let i = 0; i < 10; i++) {
      const { id } = await proposal();
      await confirm(id).expect(201);
    }
    const { id } = await proposal();
    const res = await confirm(id).expect(409);
    expect(res.body).toMatchObject({
      code: 'PENDING_LIMIT',
      details: { max: 10 },
    });
  });

  it('CA-10: descartar es idempotente y luego no se puede confirmar', async () => {
    const { id } = await proposal();
    const discard = () =>
      auth(ctx.http().post(`/orders/proposals/${id}/discard`)).expect(200);
    expect((await discard()).body.status).toBe('discarded');
    expect((await discard()).body.status).toBe('discarded');
    await confirm(id).expect(409);
  });

  it('CA-22: otro consumidor no la ve; un admin no tiene acceso; sin sesión 401', async () => {
    const { id } = await proposal();
    const other = await tokenFor(ctx, {
      ...validConsumer,
      email: 'otra@ejemplo.com',
    });
    expect((await confirm(id, delivery, other).expect(404)).body.message).toBe(
      'No encontramos esta propuesta',
    );
    await ctx
      .http()
      .post(`/orders/proposals/${id}/discard`)
      .set('Authorization', `Bearer ${other}`)
      .expect(404);
    await confirm(id, delivery, admin).expect(403);
    await ctx.http().get('/orders').expect(401);
    await confirm('no-es-uuid').expect(400);
  });

  describe('Mis pedidos (CA-13 a CA-16)', () => {
    it('CA-15: sin pedidos, lista vacía y sin datos previos', async () => {
      expect((await auth(ctx.http().get('/orders')).expect(200)).body).toEqual({
        orders: [],
        nextCursor: null,
      });
      expect(
        (await auth(ctx.http().get('/orders/delivery-defaults')).expect(200))
          .body,
      ).toEqual({ phone: null, address: null });
    });

    it('CA-13: del más reciente al más antiguo, de a 20', async () => {
      const ids: string[] = [];
      for (let i = 0; i < 22; i++) {
        const order = await ctx.prisma.order.create({
          data: {
            consumerId,
            agentId,
            ownerId: await ownerOf(ctx.prisma, agentId),
            agentName: 'Velas Aurora',
            businessName: 'Tienda',
            status: i === 0 ? 'DELIVERED' : 'PENDING',
            currency: 'GTQ',
            total: `${i}.00`,
            customerName: 'Ana',
            phone: '5555-1234',
            address: `Dirección ${i}`,
            createdAt: new Date(Date.now() - (22 - i) * 60_000),
          },
        });
        ids.push(order.id);
      }
      const first = (await auth(ctx.http().get('/orders')).expect(200)).body;
      expect(first.orders).toHaveLength(20);
      expect(first.orders[0]).toMatchObject({
        id: ids[21],
        total: '21.00',
        status: 'pending',
      });
      expect(first.nextCursor).toBe(ids[2]);
      const second = (
        await auth(ctx.http().get(`/orders?before=${first.nextCursor}`)).expect(
          200,
        )
      ).body;
      expect(second.orders.map((o: { id: string }) => o.id)).toEqual([
        ids[1],
        ids[0],
      ]);
      expect(second.orders[1].status).toBe('delivered');
      expect(second.nextCursor).toBeNull();

      // CA-6: los datos del último pedido.
      expect(
        (await auth(ctx.http().get('/orders/delivery-defaults')).expect(200))
          .body,
      ).toEqual({ phone: '5555-1234', address: 'Dirección 21' });
    });

    it('CA-14: detalle; de otro consumidor → 404', async () => {
      const { id } = await proposal();
      const { body } = await confirm(id).expect(201);
      const detail = (
        await auth(ctx.http().get(`/orders/${body.id}`)).expect(200)
      ).body;
      expect(detail.items).toHaveLength(2);
      const other = await tokenFor(ctx, {
        ...validConsumer,
        email: 'otra@ejemplo.com',
      });
      await ctx
        .http()
        .get(`/orders/${body.id}`)
        .set('Authorization', `Bearer ${other}`)
        .expect(404);
      await auth(ctx.http().get('/orders/no-es-uuid')).expect(404);
    });

    it('caso borde: si el agente se elimina, el pedido sigue con su nombre guardado', async () => {
      const { id } = await proposal();
      const { body } = await confirm(id).expect(201);
      await ctx.prisma.agent.delete({ where: { id: agentId } });
      const detail = (
        await auth(ctx.http().get(`/orders/${body.id}`)).expect(200)
      ).body;
      expect(detail).toMatchObject({
        agentId: null,
        agentName: 'Velas Aurora',
        fallbackContact: null,
        items: expect.any(Array),
      });
    });

    it('caso borde: reiniciar la conversación borra las propuestas, no los pedidos', async () => {
      const confirmed = await proposal();
      await confirm(confirmed.id).expect(201);
      await proposal();
      await ctx
        .http()
        .delete(`/chat/conversations/${agentId}`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(204);
      expect(await ctx.prisma.orderProposal.count()).toBe(0);
      expect(await ctx.prisma.order.count()).toBe(1);
    });
  });
});
