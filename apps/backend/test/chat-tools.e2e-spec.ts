import { randomUUID } from 'node:crypto';
import { ChatUsageService } from '../src/chat/chat-usage.service.js';
import { seedAgent } from './catalog-helpers.js';
import { baseUrl, deltasText, parseSse, SseClient } from './chat-helpers.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Spec 007: el chat consulta el catálogo con el MCP interno (modelo falso, `[buscar …]`). */
describe('Chat con herramientas del catálogo (e2e)', () => {
  let ctx: TestContext;
  let consumer: string;
  let consumerId: string;
  let admin: string;
  let velas: string;
  let jabones: string;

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
    velas = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Velas',
      detectedCurrency: 'GTQ',
      products: [
        { name: 'Vela de lavanda', price: '45.00' },
        { name: 'Vela de vainilla', price: '40.00' },
      ],
    });
    jabones = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones',
      status: 'DRAFT',
      products: [{ name: 'Jabón de lavanda', price: '25.00' }],
    });
  });

  const send = (agentId: string, text: string) =>
    ctx
      .http()
      .post(`/chat/conversations/${agentId}/messages`)
      .set('Authorization', `Bearer ${consumer}`)
      .send({ clientMessageId: randomUUID(), text });

  it('CA-1, CA-9: consulta el catálogo, avisa la actividad y responde con el resultado', async () => {
    const events = parseSse(
      (await send(velas, '[buscar lavanda]').expect(200)).text,
    );
    expect(events.map((e) => e.event)).toEqual([
      'message',
      'reply',
      'activity',
      'activity',
      ...events.slice(4, -1).map(() => 'delta'),
      'done',
    ]);
    expect(events[2].data).toEqual({ state: 'searching' });
    expect(events[3].data).toEqual({ state: 'writing' });
    expect(deltasText(events)).toBe(
      'Encontré 1 producto: Vela de lavanda (Q45.00)',
    );
  });

  it('CA-3, CA-6: usa el catálogo vigente de SU agente', async () => {
    await ctx.prisma.productCorrection.create({
      data: {
        agentId: velas,
        nameKey: 'vela de lavanda',
        name: 'Vela de lavanda',
        price: '42.00',
        documentPrices: ['45.00'],
      },
    });
    const events = parseSse(
      (await send(velas, '[buscar lavanda]').expect(200)).text,
    );
    // El jabón de lavanda es de otro agente: no aparece.
    expect(deltasText(events)).toBe(
      'Encontré 1 producto: Vela de lavanda (Q42.00)',
    );
  });

  it('CA-15, CA-13: el historial guarda solo el texto y cuenta un mensaje', async () => {
    await send(velas, '[buscar vainilla]').expect(200);
    const { body } = await ctx
      .http()
      .get(`/chat/conversations/${velas}`)
      .set('Authorization', `Bearer ${consumer}`)
      .expect(200);
    expect(body.messages.map((m: { text: string }) => m.text)).toEqual([
      '[buscar vainilla]',
      'Encontré 1 producto: Vela de vainilla (Q40.00)',
    ]);
    expect(await ctx.app.get(ChatUsageService).usedToday(consumerId)).toBe(1);
  });

  it('CA-5: un agente Informativo no tiene herramientas', async () => {
    const ayuda = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Ayuda',
    });
    const events = parseSse(
      (await send(ayuda, '[buscar algo]').expect(200)).text,
    );
    expect(events.some((e) => e.event === 'activity')).toBe(false);
    expect(deltasText(events)).toBe('No tengo herramientas de catálogo');
  });

  it('CA-4: sin resultados lo dice', async () => {
    const events = parseSse(
      (await send(velas, '[buscar chocolate]').expect(200)).text,
    );
    expect(deltasText(events)).toBe('No encontré productos con ese nombre');
  });

  it('CA-9: reanudar durante una consulta trae el aviso', async () => {
    const url = await baseUrl(ctx);
    const first = await SseClient.open(
      `${url}/chat/conversations/${velas}/messages`,
      {
        method: 'POST',
        token: consumer,
        body: { clientMessageId: randomUUID(), text: '[buscar lavanda]' },
      },
    );
    await first.waitFor((e) => e.event === 'activity');
    const reply = first.events.find((e) => e.event === 'reply')!.data;
    first.disconnect();

    const resumed = await SseClient.open(
      `${url}/chat/messages/${reply.id}/stream`,
      {
        method: 'GET',
        token: consumer,
      },
    );
    await resumed.waitFor((e) => e.event === 'done');
    const names = resumed.events.map((e) => e.event);
    expect(names[0]).toBe('activity');
    expect(resumed.events[0].data).toEqual({ state: 'searching' });
    expect(names.at(-1)).toBe('done');
  });

  it('CA-12: detener durante la consulta guarda la respuesta como detenida', async () => {
    const url = await baseUrl(ctx);
    const stream = await SseClient.open(
      `${url}/chat/conversations/${velas}/messages`,
      {
        method: 'POST',
        token: consumer,
        body: { clientMessageId: randomUUID(), text: '[buscar lavanda]' },
      },
    );
    await stream.waitFor((e) => e.event === 'activity');
    const reply = stream.events.find((e) => e.event === 'reply')!.data;
    const stopped = await ctx
      .http()
      .post(`/chat/messages/${reply.id}/stop`)
      .set('Authorization', `Bearer ${consumer}`)
      .expect(200);
    expect(stopped.body.status).toBe('stopped');
  });

  it('CA-14: la prueba del admin usa las mismas herramientas, también en Borrador', async () => {
    const res = await ctx
      .http()
      .post(`/agents/${jabones}/test-chat`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ messages: [{ role: 'user', text: '[buscar lavanda]' }] })
      .expect(200);
    const events = parseSse(res.text);
    expect(
      events.filter((e) => e.event === 'activity').map((e) => e.data),
    ).toEqual([{ state: 'searching' }, { state: 'writing' }]);
    expect(deltasText(events)).toBe(
      'Encontré 1 producto: Jabón de lavanda (Q25.00)',
    );
  });
});
