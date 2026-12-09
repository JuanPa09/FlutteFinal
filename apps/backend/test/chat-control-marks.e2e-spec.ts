import { randomUUID } from 'node:crypto';
import { ChatUsageService } from '../src/chat/chat-usage.service.js';
import { seedAgent } from './catalog-helpers.js';
import {
  deltasText,
  parseSse,
  recordingModel,
  withRecordingModel,
} from './chat-helpers.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Spec 012: las marcas internas del modelo nunca llegan al consumidor ni al admin. */
describe('Respuestas inválidas del modelo (e2e)', () => {
  let ctx: TestContext;
  let consumer: string;
  let admin: string;
  let consumerId: string;
  let agentId: string;
  let usage: ChatUsageService;

  beforeAll(async () => {
    ctx = await createTestApp(withRecordingModel);
    usage = ctx.app.get(ChatUsageService);
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    recordingModel.reset();
    consumer = await tokenFor(ctx, validConsumer);
    admin = await tokenFor(ctx, validAdmin);
    consumerId = (
      await ctx.prisma.user.findUniqueOrThrow({
        where: { email: validConsumer.email },
      })
    ).id;
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones Sofía',
    });
  });

  const send = (text: string) =>
    ctx
      .http()
      .post(`/chat/conversations/${agentId}/messages`)
      .set('Authorization', `Bearer ${consumer}`)
      .send({ clientMessageId: randomUUID(), text })
      .expect(200);

  const testChat = (text: string) =>
    ctx
      .http()
      .post(`/agents/${agentId}/test-chat`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ messages: [{ role: 'user', text }] })
      .expect(200);

  it('CA-1, CA-2: la marca no llega por SSE y lo guardado está limpio', async () => {
    const res = await send('[marca] hola');
    expect(res.text).not.toContain('antml');
    const events = parseSse(res.text);
    expect(deltasText(events)).toBe('Respuesta con una marca quitada.');
    expect(events.at(-1)).toMatchObject({
      event: 'done',
      data: { status: 'complete', text: 'Respuesta con una marca quitada.' },
    });
    const saved = await ctx.prisma.chatMessage.findFirstOrThrow({
      where: { role: 'ASSISTANT' },
    });
    expect(saved.text).toBe('Respuesta con una marca quitada.');
    expect(recordingModel.requests).toHaveLength(1); // no se reintentó
  });

  it('CA-3: el siguiente turno no le devuelve la marca al modelo', async () => {
    await send('[marca] hola');
    await send('¿y algo más?');
    const history = JSON.stringify(recordingModel.requests.at(-1)!.messages);
    expect(history).toContain('Respuesta con una marca quitada.');
    expect(history).not.toContain('antml');
  });

  it('CA-4, CA-5: solo basura → se reintenta una vez y falla con AI_INVALID_REPLY', async () => {
    const res = await send('[basura]');
    expect(res.text).not.toContain('antml');
    const events = parseSse(res.text);
    expect(deltasText(events)).toBe('');
    expect(events.at(-1)).toMatchObject({
      event: 'error',
      data: {
        code: 'AI_INVALID_REPLY',
        message: 'El agente no pudo responder. Intenta de nuevo.',
      },
    });
    // Un reintento automático: dos llamadas al modelo.
    expect(recordingModel.requests).toHaveLength(2);
    // RN-6.7: no se guarda el texto; RN-6.4: no cuenta para el límite diario.
    const saved = await ctx.prisma.chatMessage.findFirstOrThrow({
      where: { role: 'ASSISTANT' },
    });
    expect(saved).toMatchObject({
      status: 'FAILED',
      failureCode: 'AI_INVALID_REPLY',
      text: '',
    });
    expect(await usage.usedToday(consumerId)).toBe(0);
  });

  it('CA-5: el historial muestra el fallo con su motivo', async () => {
    await send('[basura]');
    const { body } = await ctx
      .http()
      .get(`/chat/conversations/${agentId}`)
      .set('Authorization', `Bearer ${consumer}`)
      .expect(200);
    expect(body.messages.at(-1)).toMatchObject({
      status: 'failed',
      failure: {
        code: 'AI_INVALID_REPLY',
        message: 'El agente no pudo responder. Intenta de nuevo.',
      },
    });
  });

  describe('CA-9: también en la conversación de prueba del admin', () => {
    it('limpia la marca', async () => {
      const res = await testChat('[marca]');
      expect(res.text).not.toContain('antml');
      expect(deltasText(parseSse(res.text))).toBe(
        'Respuesta con una marca quitada.',
      );
    });

    it('solo basura → reintenta y falla con AI_INVALID_REPLY', async () => {
      const res = await testChat('[basura]');
      expect(res.text).not.toContain('antml');
      expect(parseSse(res.text).at(-1)).toMatchObject({
        event: 'error',
        data: { code: 'AI_INVALID_REPLY' },
      });
      expect(recordingModel.requests).toHaveLength(2);
    });
  });
});
