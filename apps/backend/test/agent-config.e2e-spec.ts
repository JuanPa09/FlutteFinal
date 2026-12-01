import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

const fullConfig = {
  welcomeMessage:
    '¡Bienvenido a Tienda Sofía! Pregúntame por nuestros jabones.',
  tone: 'FRIENDLY',
  extraInstructions: 'Recomienda siempre el jabón de avena para piel sensible.',
  suggestedQuestions: [
    '¿Qué jabón me recomiendas?',
    '¿Hacen envíos?',
    '¿Cuál es el horario?',
  ],
  fallbackContact: 'WhatsApp 5555-1234, de lunes a viernes',
};

describe('Configuración del comportamiento (spec 004)', () => {
  let ctx: TestContext;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await ctx
        .http()
        .post('/agents')
        .set('Authorization', `Bearer ${admin}`)
        .send({ name: 'Tienda Sofía' })
        .expect(201)
    ).body.id;
  });
  afterAll(() => ctx.app.close());

  const put = (body: object, token = admin, id = agentId) =>
    ctx
      .http()
      .put(`/agents/${id}/config`)
      .set('Authorization', `Bearer ${token}`)
      .send(body);
  const config = async () =>
    (
      await ctx
        .http()
        .get(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(200)
    ).body.config;
  const fieldErrors = async (body: object) =>
    (await put(body).expect(400)).body.details.fields as Record<
      string,
      string[]
    >;

  describe('guardar (CA-1, CA-7)', () => {
    it('guarda todos los campos, los devuelve y los conserva', async () => {
      const { body } = await put(fullConfig).expect(200);
      const expected = {
        ...fullConfig,
        defaultWelcomeMessage:
          '¡Hola! Soy Tienda Sofía. ¿En qué te puedo ayudar?',
      };
      expect(body.config).toEqual(expected);
      expect(await config()).toEqual(expected);
    });

    it('conserva el orden de las preguntas que eligió el admin (reordenar)', async () => {
      const reordered = [...fullConfig.suggestedQuestions].reverse();
      await put({ ...fullConfig, suggestedQuestions: reordered }).expect(200);
      expect((await config()).suggestedQuestions).toEqual(reordered);
    });

    it('reemplaza toda la configuración: un campo que no se envía queda vacío', async () => {
      await put(fullConfig).expect(200);
      await put({ tone: 'CONCISE', suggestedQuestions: [] }).expect(200);
      expect(await config()).toMatchObject({
        welcomeMessage: null,
        tone: 'CONCISE',
        extraInstructions: null,
        suggestedQuestions: [],
        fallbackContact: null,
      });
    });

    it('RN-4.2: recorta los espacios y un texto vacío cuenta como no escrito (CA-2)', async () => {
      const { body } = await put({
        welcomeMessage: '   ',
        tone: 'PROFESSIONAL',
        extraInstructions: '  Sé amable  ',
        suggestedQuestions: ['  ¿Hacen envíos?  '],
        fallbackContact: '',
      }).expect(200);
      expect(body.config).toMatchObject({
        welcomeMessage: null,
        extraInstructions: 'Sé amable',
        suggestedQuestions: ['¿Hacen envíos?'],
        fallbackContact: null,
      });
    });

    it('acepta cada campo justo en su límite', async () => {
      await put({
        welcomeMessage: 'a'.repeat(300),
        tone: 'PROFESSIONAL',
        extraInstructions: 'b'.repeat(1000),
        suggestedQuestions: ['1', '2', '3', 'c'.repeat(100)],
        fallbackContact: 'd'.repeat(200),
      }).expect(200);
    });

    it('RN-4.6: la configuración de un agente Publicado se aplica sin despublicarlo', async () => {
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'PUBLISHED', publishedAt: new Date() },
      });
      const { body } = await put(fullConfig).expect(200);
      expect(body.status).toBe('PUBLISHED');
      expect(body.config.tone).toBe('FRIENDLY');
    });

    it('la bienvenida predeterminada sigue al nombre del agente', async () => {
      await ctx
        .http()
        .patch(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .send({ name: 'Jabones Sofía' })
        .expect(200);
      expect((await config()).defaultWelcomeMessage).toBe(
        '¡Hola! Soy Jabones Sofía. ¿En qué te puedo ayudar?',
      );
    });
  });

  describe('validación (CA-5, CA-6)', () => {
    it.each([
      [
        'welcomeMessage',
        { welcomeMessage: 'a'.repeat(301) },
        'El mensaje de bienvenida puede tener hasta 300 caracteres',
      ],
      [
        'extraInstructions',
        { extraInstructions: 'a'.repeat(1001) },
        'Las instrucciones pueden tener hasta 1.000 caracteres',
      ],
      [
        'fallbackContact',
        { fallbackContact: 'a'.repeat(201) },
        'El contacto puede tener hasta 200 caracteres',
      ],
      ['tone', { tone: 'GRACIOSO' }, 'Elige un tono de la lista'],
    ])(
      '%s fuera de límite → error en su campo',
      async (field, change, message) => {
        const errors = await fieldErrors({ ...fullConfig, ...change });
        expect(errors[field]).toContain(message);
      },
    );

    it('sin tono → error', async () => {
      const { tone: _, ...withoutTone } = fullConfig;
      expect((await fieldErrors(withoutTone)).tone).toBeDefined();
    });

    it('CA-5: más de 4 preguntas → error', async () => {
      const errors = await fieldErrors({
        ...fullConfig,
        suggestedQuestions: ['1', '2', '3', '4', '5'],
      });
      expect(errors.suggestedQuestions).toContain(
        'Puedes agregar hasta 4 preguntas sugeridas',
      );
    });

    it.each([[['¿Hacen envíos?', '   ']], [['']]])(
      'CA-5: una pregunta vacía %j → error',
      async (suggestedQuestions) => {
        const errors = await fieldErrors({ ...fullConfig, suggestedQuestions });
        expect(errors.suggestedQuestions).toContain(
          'Cada pregunta debe tener entre 1 y 100 caracteres',
        );
      },
    );

    it('CA-5: una pregunta de más de 100 caracteres → error', async () => {
      const errors = await fieldErrors({
        ...fullConfig,
        suggestedQuestions: ['a'.repeat(101)],
      });
      expect(errors.suggestedQuestions).toContain(
        'Cada pregunta debe tener entre 1 y 100 caracteres',
      );
    });

    it('CA-5: preguntas repetidas sin distinguir mayúsculas ni espacios → error', async () => {
      const errors = await fieldErrors({
        ...fullConfig,
        suggestedQuestions: ['¿Hacen envíos?', ' ¿HACEN ENVÍOS? '],
      });
      expect(errors.suggestedQuestions).toContain(
        'Las preguntas sugeridas no pueden repetirse',
      );
    });

    it.each([
      ['no es una lista', 'hola'],
      ['tiene un número', [1, '¿Hacen envíos?']],
    ])(
      'preguntas con forma inválida (%s) → 400, nunca 500',
      async (_, suggestedQuestions) => {
        const errors = await fieldErrors({ ...fullConfig, suggestedQuestions });
        expect(errors.suggestedQuestions).toBeDefined();
      },
    );

    it('un campo desconocido se rechaza', async () => {
      const errors = await fieldErrors({ ...fullConfig, model: 'otro' });
      expect(errors.model).toBeDefined();
    });

    it('CA-6: si un campo es inválido no se guarda nada', async () => {
      await put(fullConfig).expect(200);
      await put({
        ...fullConfig,
        tone: 'CONCISE',
        welcomeMessage: 'a'.repeat(301),
      }).expect(400);
      expect(await config()).toMatchObject({
        tone: 'FRIENDLY',
        welcomeMessage: fullConfig.welcomeMessage,
      });
    });
  });

  describe('privacidad (CA-21)', () => {
    it('otro admin recibe 404 y no cambia nada', async () => {
      const other = await tokenFor(ctx, secondAdmin);
      const { body } = await put(fullConfig, other).expect(404);
      expect(body.code).toBe('NOT_FOUND');
      expect((await config()).tone).toBe('PROFESSIONAL');
    });

    it('un consumidor recibe 403', async () => {
      const consumer = await tokenFor(ctx, validConsumer);
      await put(fullConfig, consumer).expect(403);
    });

    it('un agente que no existe → 404', async () => {
      await put(
        fullConfig,
        admin,
        '00000000-0000-0000-0000-000000000000',
      ).expect(404);
    });

    it('sin sesión → 401', async () => {
      await ctx
        .http()
        .put(`/agents/${agentId}/config`)
        .send(fullConfig)
        .expect(401);
    });
  });
});
