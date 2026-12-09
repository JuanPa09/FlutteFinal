import { randomUUID } from 'node:crypto';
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
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

const otherConsumer = {
  ...validConsumer,
  email: 'otro@ejemplo.com',
  fullName: 'Otro Consumidor',
};

const AGENT_KEYS = [
  'available',
  'avatarVersion',
  'businessName',
  'description',
  'id',
  'name',
  'suggestedQuestions',
  'takesOrders',
  'welcomeMessage',
];
const MESSAGE_KEYS = [
  'clientMessageId',
  'createdAt',
  'failure',
  'id',
  // Spec 008: la propuesta de pedido de la respuesta (o null).
  'proposal',
  'role',
  'status',
  'text',
];

describe('Chat del consumidor (e2e, spec 006)', () => {
  let ctx: TestContext;
  let consumer: string;
  let admin: string;
  let agentId: string;
  let url: string;

  beforeAll(async () => {
    ctx = await createTestApp(withRecordingModel);
    url = await baseUrl(ctx);
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    recordingModel.reset();
    consumer = await tokenFor(ctx, validConsumer);
    admin = await tokenFor(ctx, validAdmin);
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones Sofía',
      description: 'Jabones artesanales',
      suggestedType: 'SALES',
      suggestedQuestions: ['¿Qué jabones tienen?'],
      extraInstructions: 'Instrucción privada del admin',
      fallbackContact: 'WhatsApp 5555-1234',
    });
  });

  const send = (
    text: string,
    opts: { token?: string; id?: string; agent?: string } = {},
  ) =>
    ctx
      .http()
      .post(`/chat/conversations/${opts.agent ?? agentId}/messages`)
      .set('Authorization', `Bearer ${opts.token ?? consumer}`)
      .send({ clientMessageId: opts.id ?? randomUUID(), text });

  const thread = (token = consumer, query = '') =>
    ctx
      .http()
      .get(`/chat/conversations/${agentId}${query}`)
      .set('Authorization', `Bearer ${token}`);

  const list = (token = consumer) =>
    ctx
      .http()
      .get('/chat/conversations')
      .set('Authorization', `Bearer ${token}`);

  const openSend = (text: string) =>
    SseClient.open(`${url}/chat/conversations/${agentId}/messages`, {
      method: 'POST',
      token: consumer,
      body: { clientMessageId: randomUUID(), text },
    });

  describe('empezar y enviar', () => {
    it('CA-2: sin conversación, el historial está vacío y trae la pantalla de inicio', async () => {
      const res = await thread().expect(200);
      expect(res.body.messages).toEqual([]);
      expect(res.body.olderCursor).toBeNull();
      expect(Object.keys(res.body.agent).sort()).toEqual(AGENT_KEYS);
      expect(res.body.agent).toMatchObject({
        name: 'Jabones Sofía',
        businessName: 'Tienda Natural',
        takesOrders: true,
        welcomeMessage: '¡Hola! Soy Jabones Sofía. ¿En qué te puedo ayudar?',
        suggestedQuestions: ['¿Qué jabones tienen?'],
        available: true,
      });
    });

    it('CA-3, CA-4: el mensaje se guarda y la respuesta llega en fragmentos por SSE', async () => {
      const id = randomUUID();
      const res = await send('  ¿Qué jabones tienen?  ', { id }).expect(200);
      expect(res.headers['content-type']).toContain('text/event-stream');
      const events = parseSse(res.text);

      expect(events[0].event).toBe('message');
      expect(events[0].data).toMatchObject({
        role: 'user',
        text: '¿Qué jabones tienen?',
        status: 'complete',
        clientMessageId: id,
      });
      expect(events[1].event).toBe('reply');
      expect(events[1].data).toMatchObject({
        role: 'assistant',
        status: 'streaming',
        text: '',
      });
      expect(events.filter((e) => e.event === 'delta').length).toBeGreaterThan(
        3,
      );
      const done = events.at(-1)!;
      expect(done.event).toBe('done');
      const expected = fakeReplyText('Jabones Sofía', '¿Qué jabones tienen?');
      expect(deltasText(events)).toBe(expected);
      expect(done.data).toMatchObject({
        id: events[1].data.id,
        status: 'complete',
        text: expected,
      });

      const saved = await ctx.prisma.chatMessage.findUniqueOrThrow({
        where: { id: done.data.id },
      });
      expect(saved).toMatchObject({ status: 'COMPLETE', model: 'fake' });
      expect(saved.completedAt).not.toBeNull();
    });

    it('CA-17: el historial queda guardado y se ve desde otra sesión', async () => {
      await send('hola').expect(200);
      const login = await ctx
        .http()
        .post('/auth/login')
        .send({ email: validConsumer.email, password: validConsumer.password })
        .expect(200);
      const res = await thread(login.body.accessToken).expect(200);
      expect(res.body.messages.map((m: any) => [m.role, m.status])).toEqual([
        ['user', 'complete'],
        ['assistant', 'complete'],
      ]);
      for (const m of res.body.messages) {
        expect(Object.keys(m).sort()).toEqual(MESSAGE_KEYS);
      }
    });

    it('CA-7: reenviar el mismo clientMessageId no duplica el mensaje', async () => {
      const id = randomUUID();
      const first = parseSse((await send('hola', { id }).expect(200)).text);
      const again = parseSse((await send('hola', { id }).expect(200)).text);
      expect(again.map((e) => e.event)).toEqual(['message', 'reply', 'done']);
      expect(again[0].data.id).toBe(first[0].data.id);
      expect(again[2].data.id).toBe(first.at(-1)!.data.id);
      expect(await ctx.prisma.chatMessage.count()).toBe(2);
    });

    it.each([
      ['vacío', { text: '   ' }],
      ['de más de 2.000 caracteres', { text: 'a'.repeat(2001) }],
      ['sin clientMessageId válido', { text: 'hola', clientMessageId: 'x' }],
    ])('CA-6: un mensaje %s → 400 y no se guarda nada', async (_, body) => {
      await ctx
        .http()
        .post(`/chat/conversations/${agentId}/messages`)
        .set('Authorization', `Bearer ${consumer}`)
        .send({ clientMessageId: randomUUID(), ...body })
        .expect(400);
      expect(await ctx.prisma.conversation.count()).toBe(0);
    });

    it('2.000 caracteres exactos sí se aceptan', async () => {
      await send('a'.repeat(2000)).expect(200);
    });

    it('RN-6.2, CA-16: el modelo recibe la documentación, la configuración vigente y lo conversado', async () => {
      await send('¿Tienen jabón de avena?').expect(200);
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { tone: 'CONCISE', fallbackContact: 'correo@tienda.com' },
      });
      await send('¿y el otro?').expect(200);

      const last = recordingModel.requests.at(-1)!;
      const system = last.system.map((b) => b.text).join('\n');
      expect(system).toContain('Conocimiento secreto del agente');
      expect(system).toContain('Breve y directo');
      expect(system).toContain('correo@tienda.com');
      expect(system).toContain('Instrucción privada del admin');
      expect(last.messages.map((m) => m.role)).toEqual([
        'user',
        'assistant',
        'user',
      ]);
      expect(last.messages[0].content).toBe('¿Tienen jabón de avena?');
      expect(last.messages[2].content).toBe('¿y el otro?');
      expect(last.userId).not.toBe('');
    });

    it('011 CA-16, CA-17, CA-19: el modelo recibe el catálogo vigente con las correcciones', async () => {
      const sales = await seedAgent(ctx.prisma, validAdmin.email, {
        name: 'Velas',
        detectedCurrency: 'GTQ',
        products: [
          { name: 'Vela de lavanda', price: '45.00' },
          { name: 'Vela de eucalipto', price: '48.00' },
          { name: 'Vela de vainilla', price: '40.00' },
          { name: 'Vela de vainilla', price: '44.00' },
        ],
      });
      await ctx.prisma.productCorrection.createMany({
        data: [
          {
            agentId: sales,
            nameKey: 'vela de lavanda',
            name: 'Vela de lavanda',
            price: '42.00',
            documentPrices: ['45.00'],
          },
          {
            agentId: sales,
            nameKey: 'vela de eucalipto',
            name: 'Vela de eucalipto',
            withdrawn: true,
          },
        ],
      });
      await ctx
        .http()
        .post(`/chat/conversations/${sales}/messages`)
        .set('Authorization', `Bearer ${consumer}`)
        .send({ clientMessageId: randomUUID(), text: '¿Precios?' })
        .expect(200);

      const system = recordingModel.requests
        .at(-1)!
        .system.map((b) => b.text)
        .join('\n');
      expect(system).toContain(
        '<catalogo_vigente>\n- Vela de lavanda: 42.00\n- Vela de eucalipto: no disponible\n- Vela de vainilla: precio por confirmar\n</catalogo_vigente>',
      );
    });

    it('011: un agente Informativo no recibe el bloque del catálogo', async () => {
      await send('hola').expect(200);
      // Reglas, documentación y agente: sin el bloque del catálogo.
      expect(recordingModel.requests.at(-1)!.system).toHaveLength(3);
    });
  });

  describe('detener, desconectarse, reanudar y reintentar', () => {
    it('CA-5: "Detener" guarda lo escrito como detenida', async () => {
      const stream = await openSend('[lento]');
      await stream.waitFor((e) => e.event === 'delta');
      const reply = stream.events.find((e) => e.event === 'reply')!.data;

      const stopped = await ctx
        .http()
        .post(`/chat/messages/${reply.id}/stop`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(200);
      expect(stopped.body.status).toBe('stopped');
      expect(stopped.body.text).toMatch(/^parte 1\./);
      expect(stopped.body.text).not.toContain('parte 30.');

      const done = await stream.waitFor((e) => e.event === 'done');
      expect(done.data.status).toBe('stopped');
      await stream.finished;

      // Idempotente
      await ctx
        .http()
        .post(`/chat/messages/${reply.id}/stop`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(200);
    });

    it('CA-8: si la app se desconecta, la respuesta termina y se guarda igual', async () => {
      const stream = await openSend('[lento]');
      await stream.waitFor((e) => e.event === 'delta');
      const reply = stream.events.find((e) => e.event === 'reply')!.data;
      stream.disconnect();

      const saved = await eventually(async () => {
        const m = await ctx.prisma.chatMessage.findUniqueOrThrow({
          where: { id: reply.id },
        });
        return m.status !== 'STREAMING' && m;
      });
      expect(saved.status).toBe('COMPLETE');
      expect(saved.text).toContain('parte 30.');

      // Al volver, reanudar devuelve la respuesta completa de inmediato.
      const resumed = await ctx
        .http()
        .get(`/chat/messages/${reply.id}/stream`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(200);
      const events = parseSse(resumed.text);
      expect(events.map((e) => e.event)).toEqual(['done']);
      expect(events[0].data.text).toBe(saved.text);
    });

    it('CA-8: reanudar a mitad envía lo acumulado y sigue con los fragmentos', async () => {
      const first = await openSend('[lento]');
      await first.waitFor(
        (e) => e.event === 'delta' && e.data.text === 'parte 3. ',
      );
      const reply = first.events.find((e) => e.event === 'reply')!.data;
      first.disconnect();

      const resumed = await SseClient.open(
        `${url}/chat/messages/${reply.id}/stream`,
        {
          token: consumer,
        },
      );
      const done = await resumed.waitFor((e) => e.event === 'done');
      expect(resumed.events[0].event).toBe('snapshot');
      expect(resumed.events[0].data.text).toMatch(
        /^parte 1\. parte 2\. parte 3\. /,
      );
      expect(deltasText(resumed.events)).toBe(done.data.text);
      expect(done.data.text).toContain('parte 30.');
    });

    it('CA-7: si falla, llega el error y la respuesta queda fallida y sin texto', async () => {
      const events = parseSse((await send('hola [falla]').expect(200)).text);
      const error = events.at(-1)!;
      expect(error.event).toBe('error');
      expect(error.data).toMatchObject({
        code: 'AI_UNAVAILABLE',
        message:
          'No pudimos generar la respuesta. Inténtalo de nuevo en unos minutos.',
      });
      const res = await thread().expect(200);
      expect(res.body.messages[1]).toMatchObject({
        status: 'failed',
        text: '',
        failure: { code: 'AI_UNAVAILABLE' },
      });
    });

    it('CA-7: "Reintentar" vuelve a generar en la misma fila, sin duplicar el mensaje', async () => {
      const events = parseSse((await send('hola').expect(200)).text);
      const replyId = events.find((e) => e.event === 'reply')!.data.id;
      await ctx.prisma.chatMessage.update({
        where: { id: replyId },
        data: { status: 'FAILED', failureCode: 'AI_INTERRUPTED', text: '' },
      });

      const retried = parseSse(
        (
          await ctx
            .http()
            .post(`/chat/messages/${replyId}/retry`)
            .set('Authorization', `Bearer ${consumer}`)
            .expect(200)
        ).text,
      );
      expect(retried[0]).toMatchObject({
        event: 'reply',
        data: { id: replyId, status: 'streaming' },
      });
      expect(retried.at(-1)).toMatchObject({
        event: 'done',
        data: {
          id: replyId,
          status: 'complete',
          text: fakeReplyText('Jabones Sofía', 'hola'),
        },
      });
      expect(await ctx.prisma.chatMessage.count()).toBe(2);
    });

    it('solo se reintenta la última respuesta fallida', async () => {
      const first = parseSse((await send('uno').expect(200)).text);
      const firstReply = first.find((e) => e.event === 'reply')!.data.id;
      const retry = (id: string) =>
        ctx
          .http()
          .post(`/chat/messages/${id}/retry`)
          .set('Authorization', `Bearer ${consumer}`);

      const notFailed = await retry(firstReply).expect(409);
      expect(notFailed.body.code).toBe('REPLY_NOT_RETRYABLE');

      await ctx.prisma.chatMessage.update({
        where: { id: firstReply },
        data: { status: 'FAILED', failureCode: 'AI_ERROR' },
      });
      await send('dos').expect(200);
      await retry(firstReply).expect(409);
    });

    it('RN-6.4: con una respuesta en curso, otro envío → 409', async () => {
      const stream = await openSend('[lento]');
      await stream.waitFor((e) => e.event === 'delta');
      const res = await send('otra cosa').expect(409);
      expect(res.body).toMatchObject({
        code: 'REPLY_IN_PROGRESS',
        message: 'Espera a que termine la respuesta anterior',
      });
      const reply = stream.events.find((e) => e.event === 'reply')!.data;
      await ctx
        .http()
        .post(`/chat/messages/${reply.id}/stop`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(200);
    });

    it('RN-6.4: dos envíos a la vez → uno responde y el otro recibe 409', async () => {
      const results = await Promise.all([
        send('[lento] uno'),
        send('[lento] dos'),
      ]);
      // El primero termina su respuesta lenta completa; el otro se rechaza.
      expect(results.map((r) => r.status).sort((a, b) => a - b)).toEqual([
        200, 409,
      ]);
      expect(
        await ctx.prisma.chatMessage.count({ where: { role: 'USER' } }),
      ).toBe(1);
    });
  });

  describe('Conversaciones, historial largo y reiniciar', () => {
    it('CA-18: de la más reciente a la más antigua, con el inicio del último mensaje', async () => {
      const second = await seedAgent(ctx.prisma, validAdmin.email, {
        name: 'Soporte',
      });
      await send('hola').expect(200);
      await send('a'.repeat(300), { agent: second }).expect(200);

      const res = await list().expect(200);
      expect(res.body.map((c: any) => c.agent.name)).toEqual([
        'Soporte',
        'Jabones Sofía',
      ]);
      expect(Object.keys(res.body[0]).sort()).toEqual(['agent', 'lastMessage']);
      expect(Object.keys(res.body[0].agent).sort()).toEqual([
        'available',
        'avatarVersion',
        'businessName',
        'id',
        'name',
      ]);
      expect(res.body[1].lastMessage).toMatchObject({
        role: 'assistant',
        text: fakeReplyText('Jabones Sofía', 'hola'),
      });
      expect(res.body[0].lastMessage.text).toHaveLength(120);
    });

    it('CA-19: sin conversaciones → lista vacía', async () => {
      expect((await list().expect(200)).body).toEqual([]);
    });

    it('CA-21: el historial largo se pagina de 30 en 30 hacia atrás', async () => {
      await send('primero').expect(200);
      const conversation = await ctx.prisma.conversation.findFirstOrThrow();
      const base = Date.now() + 1000;
      await ctx.prisma.chatMessage.createMany({
        data: Array.from({ length: 33 }, (_, i) => ({
          conversationId: conversation.id,
          role: i % 2 ? ('ASSISTANT' as const) : ('USER' as const),
          text: `m${i}`,
          createdAt: new Date(base + i * 10),
        })),
      });

      const page1 = await thread().expect(200);
      expect(page1.body.messages).toHaveLength(30);
      expect(page1.body.messages.at(-1).text).toBe('m32');
      expect(page1.body.messages[0].text).toBe('m3');
      const page2 = await thread(
        consumer,
        `?before=${page1.body.olderCursor}`,
      ).expect(200);
      expect(page2.body.messages.map((m: any) => m.text)).toEqual([
        'primero',
        fakeReplyText('Jabones Sofía', 'primero'),
        'm0',
        'm1',
        'm2',
      ]);
      expect(page2.body.olderCursor).toBeNull();

      await thread(consumer, `?before=${randomUUID()}`).expect(400);
      await thread(consumer, '?before=no-es-uuid').expect(400);
    });

    it('CA-20: reiniciar borra la conversación y vuelve a la pantalla de inicio', async () => {
      await send('hola').expect(200);
      await ctx
        .http()
        .delete(`/chat/conversations/${agentId}`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(204);
      expect((await list().expect(200)).body).toEqual([]);
      expect((await thread().expect(200)).body.messages).toEqual([]);
      expect(await ctx.prisma.chatMessage.count()).toBe(0);
      await ctx
        .http()
        .delete(`/chat/conversations/${agentId}`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(204);
    });

    it('CA-20: reiniciar con una respuesta en curso la detiene', async () => {
      const stream = await openSend('[lento]');
      await stream.waitFor((e) => e.event === 'delta');
      await ctx
        .http()
        .delete(`/chat/conversations/${agentId}`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(204);
      await stream.finished;
      expect(await ctx.prisma.conversation.count()).toBe(0);
      // Se puede volver a empezar enseguida.
      await send('de nuevo').expect(200);
    });
  });

  describe('agente no disponible (CA-22, CA-23)', () => {
    it('Borrador o inexistente sin conversación → 404 con el mensaje', async () => {
      const draft = await seedAgent(ctx.prisma, validAdmin.email, {
        name: 'Borrador',
        status: 'DRAFT',
      });
      for (const id of [draft, randomUUID()]) {
        const res = await send('hola', { agent: id }).expect(404);
        expect(res.body.message).toBe(
          'Este agente no está disponible por ahora',
        );
        await ctx
          .http()
          .get(`/chat/conversations/${id}`)
          .set('Authorization', `Bearer ${consumer}`)
          .expect(404);
      }
    });

    it('despublicado: el historial sigue en solo lectura; enviar → 404; al republicar se reanuda', async () => {
      await send('hola').expect(200);
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'DRAFT' },
      });

      const res = await thread().expect(200);
      expect(res.body.messages).toHaveLength(2);
      expect(res.body.agent).toMatchObject({
        available: false,
        description: null,
        takesOrders: false,
        avatarVersion: null,
        suggestedQuestions: [],
      });
      expect((await list().expect(200)).body[0].agent.available).toBe(false);
      await send('¿sigues?').expect(404);

      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'PUBLISHED' },
      });
      await send('¿sigues?').expect(200);
    });

    it('CA-23: una respuesta en curso termina aunque el agente se despublique', async () => {
      const stream = await openSend('[lento]');
      await stream.waitFor((e) => e.event === 'delta');
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'DRAFT' },
      });
      const done = await stream.waitFor((e) => e.event === 'done');
      expect(done.data.status).toBe('complete');
    });

    it('eliminado: la conversación desaparece', async () => {
      await send('hola').expect(200);
      await ctx.prisma.agent.delete({ where: { id: agentId } });
      expect((await list().expect(200)).body).toEqual([]);
      expect(await ctx.prisma.chatMessage.count()).toBe(0);
    });
  });

  describe('privacidad (CA-28, CA-29)', () => {
    it('ninguna respuesta incluye la documentación, las instrucciones ni el contacto', async () => {
      const sent = await send('hola').expect(200);
      const bodies = [
        sent.text,
        JSON.stringify((await thread().expect(200)).body),
        JSON.stringify((await list().expect(200)).body),
      ].join('\n');
      expect(bodies).not.toContain('Conocimiento secreto');
      expect(bodies).not.toContain('Instrucción privada');
      expect(bodies).not.toContain('5555-1234');
    });

    it('otro consumidor no ve ni toca la conversación', async () => {
      const events = parseSse((await send('hola').expect(200)).text);
      const replyId = events.find((e) => e.event === 'reply')!.data.id;
      const other = await tokenFor(ctx, otherConsumer);

      expect((await list(other).expect(200)).body).toEqual([]);
      expect((await thread(other).expect(200)).body.messages).toEqual([]);
      const auth = { Authorization: `Bearer ${other}` };
      await ctx
        .http()
        .get(`/chat/messages/${replyId}/stream`)
        .set(auth)
        .expect(404);
      await ctx
        .http()
        .post(`/chat/messages/${replyId}/stop`)
        .set(auth)
        .expect(404);
      await ctx
        .http()
        .post(`/chat/messages/${replyId}/retry`)
        .set(auth)
        .expect(404);
      await ctx
        .http()
        .delete(`/chat/conversations/${agentId}`)
        .set(auth)
        .expect(204);
      expect(await ctx.prisma.chatMessage.count()).toBe(2);
    });

    it('un admin no tiene acceso al chat del consumidor; sin sesión → 401', async () => {
      await list(admin).expect(403);
      await send('hola', { token: admin }).expect(403);
      await ctx.http().get('/chat/conversations').expect(401);
    });
  });
});
