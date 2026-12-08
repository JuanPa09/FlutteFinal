import { ChatUsageService } from '../src/chat/chat-usage.service.js';
import { fakeReplyText } from '../src/chat/model/fake-chat.model.js';
import { seedAgent } from './catalog-helpers.js';
import {
  baseUrl,
  deltasText,
  eventually,
  parseSse,
  recordingModel,
  SseClient,
  withRecordingModel,
} from './chat-helpers.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Spec 006, CA-25 a CA-28: conversación de prueba del admin. */
describe('Conversación de prueba del admin (e2e)', () => {
  let ctx: TestContext;
  let admin: string;
  let adminId: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp(withRecordingModel);
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    recordingModel.reset();
    admin = await tokenFor(ctx, validAdmin);
    adminId = (
      await ctx.prisma.user.findUniqueOrThrow({
        where: { email: validAdmin.email },
      })
    ).id;
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones Sofía',
      status: 'DRAFT',
      fallbackContact: 'WhatsApp 5555-1234',
    });
  });

  const test = (
    messages: unknown,
    opts: { token?: string; agent?: string } = {},
  ) =>
    ctx
      .http()
      .post(`/agents/${opts.agent ?? agentId}/test-chat`)
      .set('Authorization', `Bearer ${opts.token ?? admin}`)
      .send({ messages });

  it('CA-25: en Borrador responde con la configuración y el conocimiento vigentes', async () => {
    const res = await test([{ role: 'user', text: '¿Qué venden?' }]).expect(
      200,
    );
    expect(res.headers['content-type']).toContain('text/event-stream');
    const events = parseSse(res.text);
    const expected = fakeReplyText('Jabones Sofía', '¿Qué venden?');
    expect(deltasText(events)).toBe(expected);
    expect(events.at(-1)).toEqual({
      event: 'done',
      data: { status: 'complete', text: expected },
    });
    const system = recordingModel.requests[0].system
      .map((b) => b.text)
      .join('\n');
    expect(system).toContain('Conocimiento secreto del agente');
    expect(system).toContain('WhatsApp 5555-1234');
  });

  it('CA-25: también en Publicado, y con el historial que envía la app (CA-16)', async () => {
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { status: 'PUBLISHED' },
    });
    await test([
      { role: 'user', text: '¿Tienen avena?' },
      { role: 'assistant', text: 'Sí, a Q25.' },
      { role: 'assistant', text: '' },
      { role: 'user', text: '¿y lavanda?' },
    ]).expect(200);
    expect(recordingModel.requests[0].messages).toEqual([
      { role: 'user', content: '¿Tienen avena?' },
      { role: 'assistant', content: 'Sí, a Q25.' },
      { role: 'user', content: '¿y lavanda?' },
    ]);
  });

  it('011: la prueba del admin usa el catálogo vigente', async () => {
    const sales = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Velas',
      status: 'DRAFT',
      products: [{ name: 'Vela', price: '50.00' }],
    });
    await ctx
      .http()
      .patch(`/agents/${sales}/catalog/items`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ key: 'vela', price: '45.00' })
      .expect(200);
    await test([{ role: 'user', text: '¿Precio?' }], { agent: sales }).expect(
      200,
    );
    const system = recordingModel.requests[0].system
      .map((b) => b.text)
      .join('\n');
    expect(system).toContain('- Vela: 45.00');
  });

  it('CA-26: no se guarda nada', async () => {
    await test([{ role: 'user', text: 'hola' }]).expect(200);
    expect(await ctx.prisma.conversation.count()).toBe(0);
    expect(await ctx.prisma.chatMessage.count()).toBe(0);
  });

  it('CA-26: cerrar la conexión la detiene', async () => {
    const url = await baseUrl(ctx);
    const stream = await SseClient.open(`${url}/agents/${agentId}/test-chat`, {
      method: 'POST',
      token: admin,
      body: { messages: [{ role: 'user', text: '[lento]' }] },
    });
    await stream.waitFor((e) => e.event === 'delta');
    const startedAt = Date.now();
    stream.disconnect();
    // Se detiene enseguida (completa tardaría ~6 s) y no queda nada guardado.
    const result = await eventually(
      async () => recordingModel.results[0],
      3000,
    );
    expect(result.stopReason).toBe('aborted');
    expect(Date.now() - startedAt).toBeLessThan(3000);
    expect(await ctx.prisma.chatMessage.count()).toBe(0);
    // Detenida cuenta como un mensaje del día (RN-6.4).
    expect(await ctx.app.get(ChatUsageService).usedToday(adminId)).toBe(1);
  });

  it('CA-27: sin conocimiento → 409 con el mensaje', async () => {
    const empty = await ctx.prisma.agent.create({
      data: { ownerId: adminId, name: 'Nuevo', nameKey: 'nuevo' },
    });
    const res = await test([{ role: 'user', text: 'hola' }], {
      agent: empty.id,
    }).expect(409);
    expect(res.body).toMatchObject({
      code: 'NO_KNOWLEDGE',
      message:
        'Tu agente todavía no tiene conocimiento. Agrega fuentes y espera a que termine el análisis.',
    });
  });

  it('CA-7: si falla, llega el error y no cuenta para el límite', async () => {
    const events = parseSse(
      (await test([{ role: 'user', text: '[falla]' }]).expect(200)).text,
    );
    expect(events.at(-1)).toMatchObject({
      event: 'error',
      data: { code: 'AI_UNAVAILABLE' },
    });
    expect(await ctx.app.get(ChatUsageService).usedToday(adminId)).toBe(0);
  });

  it('RN-6.4: cuenta para el límite del admin', async () => {
    await ctx.prisma.$executeRaw`
      INSERT INTO chat_usage ("userId", day, count)
      VALUES (${adminId}, (now() AT TIME ZONE 'America/Guatemala')::date, 50)`;
    const res = await test([{ role: 'user', text: 'hola' }]).expect(429);
    expect(res.body.code).toBe('DAILY_LIMIT_REACHED');
  });

  it.each([
    ['vacía', []],
    [
      'que termina con el agente',
      [
        { role: 'user', text: 'a' },
        { role: 'assistant', text: 'b' },
      ],
    ],
    ['con un rol inválido', [{ role: 'system', text: 'a' }]],
    ['con un mensaje vacío al final', [{ role: 'user', text: '  ' }]],
    [
      'con un mensaje tuyo de más de 2.000',
      [{ role: 'user', text: 'a'.repeat(2001) }],
    ],
    [
      'de más de 40 turnos',
      Array.from({ length: 41 }, () => ({ role: 'user', text: 'a' })),
    ],
  ])('una conversación %s → 400', async (_, messages) => {
    const res = await test(messages).expect(400);
    expect(res.body.code).toBe('VALIDATION_ERROR');
  });

  it('CA-28: el agente de otro admin no existe; un consumidor no tiene acceso', async () => {
    const other = await tokenFor(ctx, secondAdmin);
    const res = await test([{ role: 'user', text: 'hola' }], {
      token: other,
    }).expect(404);
    expect(res.body.message).toBe('No encontramos este agente');
    const consumer = await tokenFor(ctx, validConsumer);
    await test([{ role: 'user', text: 'hola' }], { token: consumer }).expect(
      403,
    );
    await ctx.http().post(`/agents/${agentId}/test-chat`).send({}).expect(401);
  });
});
