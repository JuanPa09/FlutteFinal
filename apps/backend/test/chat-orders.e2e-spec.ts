import { randomUUID } from 'node:crypto';
import { seedAgent } from './catalog-helpers.js';
import { deltasText, parseSse } from './chat-helpers.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Spec 008: propuestas de pedido en el chat (modelo falso, `[pedir …]` y `[estado]`). */
describe('Chat con pedidos (e2e)', () => {
  let ctx: TestContext;
  let consumer: string;
  let admin: string;
  let agentId: string;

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
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Velas',
      detectedCurrency: 'GTQ',
      products: [
        { name: 'Vela de lavanda', price: '45.00' },
        { name: 'Vela de vainilla', price: '40.00' },
      ],
    });
  });

  const send = (text: string, agent = agentId) =>
    ctx
      .http()
      .post(`/chat/conversations/${agent}/messages`)
      .set('Authorization', `Bearer ${consumer}`)
      .send({ clientMessageId: randomUUID(), text });

  const thread = async () =>
    (
      await ctx
        .http()
        .get(`/chat/conversations/${agentId}`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(200)
    ).body;

  it('CA-1, CA-2: [pedir …] envía el evento proposal y queda en el historial', async () => {
    const events = parseSse(
      (await send('[pedir vela de lavanda x2]').expect(200)).text,
    );
    const proposal = events.find((e) => e.event === 'proposal')!.data;
    expect(proposal).toMatchObject({
      status: 'open',
      total: '90.00',
      currency: 'GTQ',
      test: false,
      items: [{ name: 'Vela de lavanda', quantity: 2, subtotal: '90.00' }],
    });
    expect(deltasText(events)).toContain('Total Q90,00');
    const done = events.at(-1)!;
    expect(done.event).toBe('done');
    expect(done.data.proposal).toMatchObject({ id: proposal.id });

    const { messages } = await thread();
    expect(messages[0].proposal).toBeNull();
    expect(messages[1].proposal).toMatchObject({
      id: proposal.id,
      status: 'open',
    });
    // CA-12: proponer no crea pedidos.
    expect(await ctx.prisma.order.count()).toBe(0);
  });

  it('CA-5, CA-11: la nueva reemplaza a la anterior; confirmada muestra su número', async () => {
    await send('[pedir vela de lavanda x1]').expect(200);
    await send('[pedir vela de vainilla x3]').expect(200);
    let { messages } = await thread();
    const [first, second] = [messages[1].proposal, messages[3].proposal];
    expect(first.status).toBe('replaced');
    expect(second.status).toBe('open');

    const order = await ctx
      .http()
      .post('/orders')
      .set('Authorization', `Bearer ${consumer}`)
      .send({ proposalId: second.id, phone: '5555-1234', address: 'Zona 1' })
      .expect(201);
    ({ messages } = await thread());
    expect(messages[3].proposal).toMatchObject({
      status: 'confirmed',
      orderId: order.body.id,
      orderNumber: order.body.number,
    });
  });

  it('CA-3: un producto que no está → el agente lo explica y no hay propuesta', async () => {
    const events = parseSse(
      (await send('[pedir chocolate x1]').expect(200)).text,
    );
    expect(events.some((e) => e.event === 'proposal')).toBe(false);
    expect(deltasText(events)).toContain('"chocolate" no está en el catálogo');
    expect(await ctx.prisma.orderProposal.count()).toBe(0);
  });

  it('RN-6.7: si la respuesta falla, su propuesta no queda', async () => {
    const events = parseSse(
      (await send('[pedir vela de lavanda x1] [falla]').expect(200)).text,
    );
    expect(events.at(-1)!.event).toBe('error');
    expect(await ctx.prisma.orderProposal.count()).toBe(0);
  });

  it('CA-17: [estado] consulta los pedidos del consumidor con este agente', async () => {
    let events = parseSse((await send('[estado]').expect(200)).text);
    expect(deltasText(events)).toBe(
      'El consumidor no tiene pedidos con este negocio.',
    );

    await send('[pedir vela de lavanda x2]').expect(200);
    const { messages } = await thread();
    const order = await ctx
      .http()
      .post('/orders')
      .set('Authorization', `Bearer ${consumer}`)
      .send({
        proposalId: messages[3].proposal.id,
        phone: '5555-1234',
        address: 'Zona 1',
      })
      .expect(201);
    events = parseSse((await send('[estado]').expect(200)).text);
    expect(JSON.parse(deltasText(events))).toEqual([
      expect.objectContaining({
        number: order.body.number,
        status: 'Pendiente',
        items: ['2 × Vela de lavanda'],
      }),
    ]);
  });

  it('CA-19: un agente Informativo no toma pedidos', async () => {
    const ayuda = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Ayuda',
    });
    const events = parseSse(
      (await send('[pedir algo x1]', ayuda).expect(200)).text,
    );
    expect(deltasText(events)).toBe('No puedo tomar pedidos por este chat');
  });

  it('CA-21: en la prueba del admin la propuesta se ve, pero no se guarda', async () => {
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { status: 'DRAFT' },
    });
    const res = await ctx
      .http()
      .post(`/agents/${agentId}/test-chat`)
      .set('Authorization', `Bearer ${admin}`)
      .send({
        messages: [{ role: 'user', text: '[pedir vela de lavanda x2]' }],
      })
      .expect(200);
    const proposal = parseSse(res.text).find(
      (e) => e.event === 'proposal',
    )!.data;
    expect(proposal).toMatchObject({ test: true, total: '90.00' });
    expect(await ctx.prisma.orderProposal.count()).toBe(0);
  });
});
