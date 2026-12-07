import { randomUUID } from 'node:crypto';
import { ChatUsageService } from '../src/chat/chat-usage.service.js';
import { seedAgent } from './catalog-helpers.js';
import { baseUrl, parseSse, SseClient } from './chat-helpers.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** RN-6.4, CA-24: 50 mensajes con respuesta por día. */
describe('Chat: límite diario por los endpoints (e2e)', () => {
  let ctx: TestContext;
  let usage: ChatUsageService;
  let consumer: string;
  let consumerId: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
    usage = ctx.app.get(ChatUsageService);
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    consumer = await tokenFor(ctx, validConsumer);
    await tokenFor(ctx, validAdmin);
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones',
    });
    consumerId = (
      await ctx.prisma.user.findUniqueOrThrow({
        where: { email: validConsumer.email },
      })
    ).id;
  });

  const useToday = (count: number) => ctx.prisma.$executeRaw`
    INSERT INTO chat_usage ("userId", day, count)
    VALUES (${consumerId}, (now() AT TIME ZONE 'America/Guatemala')::date, ${count})`;

  const send = (text: string) =>
    ctx
      .http()
      .post(`/chat/conversations/${agentId}/messages`)
      .set('Authorization', `Bearer ${consumer}`)
      .send({ clientMessageId: randomUUID(), text });

  it('CA-24: el mensaje 50 se responde; el 51 → 429 y no se guarda', async () => {
    await useToday(49);
    await send('el 50').expect(200);
    const res = await send('el 51').expect(429);
    expect(res.body).toMatchObject({
      code: 'DAILY_LIMIT_REACHED',
      message: 'Llegaste al límite de mensajes de hoy. Vuelve mañana.',
    });
    expect(
      await ctx.prisma.chatMessage.count({ where: { role: 'USER' } }),
    ).toBe(1);
  });

  it('CA-24: al llegar al límite sin conversación, no se crea ninguna', async () => {
    await useToday(50);
    await send('hola').expect(429);
    expect(await ctx.prisma.conversation.count()).toBe(0);
  });

  it('RN-6.4: una respuesta fallida no cuenta', async () => {
    await useToday(49);
    const events = parseSse((await send('hola [falla]').expect(200)).text);
    expect(events.at(-1)!.event).toBe('error');
    expect(await usage.usedToday(consumerId)).toBe(49);
    await send('ahora sí').expect(200);
  });

  it('RN-6.4: una respuesta detenida sí cuenta', async () => {
    const url = await baseUrl(ctx);
    const stream = await SseClient.open(
      `${url}/chat/conversations/${agentId}/messages`,
      {
        method: 'POST',
        token: consumer,
        body: { clientMessageId: randomUUID(), text: '[lento]' },
      },
    );
    await stream.waitFor((e) => e.event === 'delta');
    const reply = stream.events.find((e) => e.event === 'reply')!.data;
    await ctx
      .http()
      .post(`/chat/messages/${reply.id}/stop`)
      .set('Authorization', `Bearer ${consumer}`)
      .expect(200);
    expect(await usage.usedToday(consumerId)).toBe(1);
  });

  it('RN-6.4: reintentar cuenta como un mensaje y respeta el límite', async () => {
    const events = parseSse((await send('hola').expect(200)).text);
    const replyId = events.find((e) => e.event === 'reply')!.data.id;
    await ctx.prisma.chatMessage.update({
      where: { id: replyId },
      data: { status: 'FAILED', failureCode: 'AI_INTERRUPTED' },
    });
    await ctx.prisma.$executeRaw`UPDATE chat_usage SET count = 50`;
    const res = await ctx
      .http()
      .post(`/chat/messages/${replyId}/retry`)
      .set('Authorization', `Bearer ${consumer}`)
      .expect(429);
    expect(res.body.code).toBe('DAILY_LIMIT_REACHED');
    const still = await ctx.prisma.chatMessage.findUniqueOrThrow({
      where: { id: replyId },
    });
    expect(still.status).toBe('FAILED');
  });

  it('el límite es por consumidor', async () => {
    await useToday(50);
    const other = await tokenFor(ctx, {
      ...validConsumer,
      email: 'otra@ejemplo.com',
    });
    await ctx
      .http()
      .post(`/chat/conversations/${agentId}/messages`)
      .set('Authorization', `Bearer ${other}`)
      .send({ clientMessageId: randomUUID(), text: 'hola' })
      .expect(200);
  });
});
