import { IngestionWorker } from '../src/ingestion/ingestion.worker.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

const catalog = [
  'Tienda Natural — catálogo 2026',
  'Jabón de avena — Q25.00',
  'Champú de romero — Q48.50',
  'Servidor MCP para pedidos: https://mcp.tienda-natural.com/mcp',
  'Envíos a todo el país. '.repeat(20),
].join('\n');

const catalogWithoutCurrency = [
  'Lista de precios',
  'Vela aromática, 12.50',
  'Difusor, 40',
  'texto '.repeat(50),
].join('\n');

describe('Publicación (spec 004)', () => {
  let ctx: TestContext;
  let worker: IngestionWorker;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
    worker = ctx.app.get(IngestionWorker);
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await as(admin).post('/agents', { name: 'Tienda Sofía' }).expect(201)
    ).body.id;
  });
  afterAll(() => ctx.app.close());

  function as(token: string) {
    const auth = (req: ReturnType<ReturnType<TestContext['http']>['get']>) =>
      req.set('Authorization', `Bearer ${token}`);
    return {
      get: (path: string) => auth(ctx.http().get(path)),
      post: (path: string, body: object = {}) =>
        auth(ctx.http().post(path)).send(body),
      patch: (path: string, body: object) =>
        auth(ctx.http().patch(path)).send(body),
      put: (path: string, body: object) =>
        auth(ctx.http().put(path)).send(body),
      delete: (path: string) => auth(ctx.http().delete(path)),
      upload: (text: string, name: string) =>
        auth(ctx.http().post(`/agents/${agentId}/sources/files`)).attach(
          'file',
          Buffer.from(text),
          name,
        ),
    };
  }

  const detail = async () =>
    (await as(admin).get(`/agents/${agentId}`).expect(200)).body;
  const listed = async () =>
    (await as(admin).get('/agents').expect(200)).body[0];
  const uploadAndProcess = async (text: string, name = 'catalogo.txt') => {
    const { body } = await as(admin).upload(text, name).expect(201);
    await worker.runUntilIdle();
    return body.id as string;
  };
  const describeAgent = () =>
    as(admin)
      .patch(`/agents/${agentId}`, { description: 'Jabones artesanales' })
      .expect(200);
  const publish = (token = admin) =>
    as(token).post(`/agents/${agentId}/publish`);
  const unpublish = (token = admin) =>
    as(token).post(`/agents/${agentId}/unpublish`);
  const removeSource = (sourceId: string) =>
    as(admin).delete(`/agents/${agentId}/sources/${sourceId}`);
  /** Un agente de Ventas con descripción, una fuente Lista y moneda (GTQ). */
  const publishable = async () => {
    await describeAgent();
    return uploadAndProcess(catalog);
  };
  const reasons = (body: {
    publication: { requirements: { key: string; reason: string | null }[] };
  }) =>
    Object.fromEntries(
      body.publication.requirements.map((r) => [r.key, r.reason]),
    );

  describe('detalle y lista ampliados', () => {
    it('CA-2: un agente nuevo trae la configuración por defecto y sin imagen', async () => {
      const body = await detail();
      expect(body.config).toEqual({
        welcomeMessage: null,
        defaultWelcomeMessage:
          '¡Hola! Soy Tienda Sofía. ¿En qué te puedo ayudar?',
        tone: 'PROFESSIONAL',
        extraInstructions: null,
        suggestedQuestions: [],
        fallbackContact: null,
      });
      expect(body.avatarVersion).toBeNull();
      expect(body.attention).toEqual([]);
    });

    it('CA-13: un agente nuevo informa qué le falta para publicarse', async () => {
      const body = await detail();
      expect(body.publication).toEqual({
        canPublish: false,
        requirements: [
          { key: 'DESCRIPTION', met: false, reason: 'DESCRIPTION_MISSING' },
          { key: 'KNOWLEDGE', met: false, reason: 'NO_READY_SOURCES' },
          { key: 'IDLE', met: true, reason: null },
        ],
        warnings: { failedSources: 0, catalogReview: 0 },
        publishedAt: null,
        attention: [],
      });
    });

    it('RN-4.4: con descripción, conocimiento y moneda se puede publicar; los MCP no avisan (CA-15, spec 009 P4)', async () => {
      await describeAgent();
      await uploadAndProcess(catalog);

      const body = await detail();
      expect(body.publication.canPublish).toBe(true);
      expect(reasons(body)).toEqual({
        DESCRIPTION: null,
        KNOWLEDGE: null,
        IDLE: null,
        CURRENCY: null,
      });
      // El catálogo declara un MCP: se detecta (003), pero no se conecta ni avisa.
      expect(body.analysis.mcpServers).toHaveLength(1);
      expect(body.publication.warnings).toEqual({
        failedSources: 0,
        catalogReview: 0,
      });
    });

    it('RN-4.4 requisito 3: mientras una fuente se procesa no se puede publicar', async () => {
      await describeAgent();
      await uploadAndProcess(catalog);
      await as(admin).upload(catalog, 'otro.txt').expect(201);

      const body = await detail();
      expect(reasons(body).IDLE).toBe('PROCESSING');
      expect(reasons(body).KNOWLEDGE).toBeNull();
      expect(body.publication.canPublish).toBe(false);
    });

    it('RN-4.4 requisito 4: Ventas sin moneda no se puede publicar', async () => {
      await describeAgent();
      await uploadAndProcess(catalogWithoutCurrency);

      const body = await detail();
      expect(body.effectiveType).toBe('SALES');
      expect(reasons(body).CURRENCY).toBe('CURRENCY_MISSING');
      expect(body.publication.canPublish).toBe(false);
    });

    it('CA-19: la lista y el detalle de un Publicado sin fuentes Listas muestran "Necesita atención"', async () => {
      await describeAgent();
      const sourceId = await uploadAndProcess(catalog);
      await publish().expect(200);
      // Simula que la fuente falló al volver a procesarla.
      await ctx.prisma.source.update({
        where: { id: sourceId },
        data: { status: 'FAILED', failureCode: 'FETCH_FAILED' },
      });

      expect((await detail()).attention).toEqual(['NO_READY_SOURCES']);
      const summary = await listed();
      expect(summary.attention).toEqual(['NO_READY_SOURCES']);
      expect(summary.avatarVersion).toBeNull();
      expect(summary.sourceCount).toBe(1);
      expect(summary.effectiveType).toBe('SALES');
    });
  });

  describe('publicar (CA-13, CA-14, CA-16)', () => {
    it('con todos los requisitos pasa a Publicado y guarda la fecha', async () => {
      await publishable();
      const before = Date.now();

      const { body } = await publish().expect(200);

      expect(body.status).toBe('PUBLISHED');
      const publishedAt = Date.parse(body.publication.publishedAt);
      expect(publishedAt).toBeGreaterThanOrEqual(before - 1000);
      expect((await listed()).status).toBe('PUBLISHED');
    });

    it('CA-14: si falta algo responde 409 con lo que falta y no publica', async () => {
      await uploadAndProcess(catalog); // sin descripción

      const { body } = await publish().expect(409);

      expect(body).toMatchObject({
        code: 'AGENT_NOT_PUBLISHABLE',
        message: 'Todavía faltan requisitos para publicar',
        details: {
          requirements: [
            { key: 'DESCRIPTION', met: false, reason: 'DESCRIPTION_MISSING' },
          ],
        },
      });
      expect((await detail()).status).toBe('DRAFT');
    });

    it('CA-14: el servidor verifica al publicar aunque la app creyera que se podía (fuente nueva en proceso)', async () => {
      await publishable();
      expect((await detail()).publication.canPublish).toBe(true);
      // Otro dispositivo agrega una fuente justo antes de publicar.
      await as(admin).upload(catalog, 'nuevo.txt').expect(201);

      const { body } = await publish().expect(409);
      expect(body.details.requirements).toEqual([
        { key: 'IDLE', met: false, reason: 'PROCESSING' },
      ]);
    });

    it('RN-4.4: Ventas sin moneda no se publica hasta elegirla (003 CA-21)', async () => {
      await describeAgent();
      await uploadAndProcess(catalogWithoutCurrency);

      const { body } = await publish().expect(409);
      expect(body.details.requirements).toEqual([
        { key: 'CURRENCY', met: false, reason: 'CURRENCY_MISSING' },
      ]);

      await as(admin)
        .put(`/agents/${agentId}/currency`, { currency: 'USD' })
        .expect(200);
      await publish().expect(200);
    });

    it('un agente sin fuentes no se publica', async () => {
      await describeAgent();
      const { body } = await publish().expect(409);
      expect(body.details.requirements).toEqual([
        { key: 'KNOWLEDGE', met: false, reason: 'NO_READY_SOURCES' },
      ]);
    });

    it('publicar dos veces no cambia nada (idempotente)', async () => {
      await publishable();
      const first = (await publish().expect(200)).body;
      const second = (await publish().expect(200)).body;
      expect(second.publication.publishedAt).toBe(
        first.publication.publishedAt,
      );
    });

    it('dos publicaciones simultáneas terminan en un único Publicado (caso borde)', async () => {
      await publishable();
      const [a, b] = await Promise.all([publish(), publish()]);
      expect([a.status, b.status]).toEqual([200, 200]);
      expect(a.body.publication.publishedAt).toBe(
        b.body.publication.publishedAt,
      );
    });
  });

  describe('despublicar (CA-17)', () => {
    it('vuelve a Borrador y conserva la configuración, las fuentes y el conocimiento', async () => {
      await publishable();
      await as(admin)
        .put(`/agents/${agentId}/config`, {
          tone: 'FRIENDLY',
          suggestedQuestions: ['¿Hacen envíos?'],
        })
        .expect(200);
      const published = (await publish().expect(200)).body;

      const { body } = await unpublish().expect(200);

      expect(body.status).toBe('DRAFT');
      expect(body.config.tone).toBe('FRIENDLY');
      expect(body.sources).toHaveLength(1);
      expect(body.analysis.status).toBe('READY');
      expect(body.analysis.productCount).toBe(2);
      // La fecha de la última publicación se conserva.
      expect(body.publication.publishedAt).toBe(
        published.publication.publishedAt,
      );
    });

    it('es idempotente y se puede volver a publicar', async () => {
      await publishable();
      await publish().expect(200);
      await unpublish().expect(200);
      await unpublish().expect(200);
      expect((await publish().expect(200)).body.status).toBe('PUBLISHED');
    });
  });

  describe('eliminar un Publicado (CA-18)', () => {
    it('se impide con el mensaje de la spec; despublicado sí se elimina', async () => {
      await publishable();
      await publish().expect(200);

      const { body } = await as(admin).delete(`/agents/${agentId}`).expect(409);
      expect(body).toMatchObject({
        code: 'AGENT_PUBLISHED',
        message: 'Despublica el agente antes de eliminarlo',
      });
      expect((await detail()).status).toBe('PUBLISHED');

      await unpublish().expect(200);
      await as(admin).delete(`/agents/${agentId}`).expect(204);
    });
  });

  describe('última fuente Lista de un Publicado (CA-20)', () => {
    it('no se puede quitar', async () => {
      const sourceId = await publishable();
      await publish().expect(200);

      const { body } = await removeSource(sourceId).expect(409);
      expect(body).toMatchObject({
        code: 'LAST_READY_SOURCE',
        message: 'Despublica el agente para quitar su última fuente',
      });
      expect((await detail()).sources).toHaveLength(1);
    });

    it('con dos Listas se puede quitar una, pero no la segunda', async () => {
      const first = await publishable();
      const second = await uploadAndProcess(catalog, 'otro.txt');
      await publish().expect(200);

      await removeSource(first).expect(204);
      await removeSource(second).expect(409);
    });

    it('una fuente Con error de un Publicado sí se puede quitar', async () => {
      await publishable();
      // Una URL que no se pudo descargar (como en la spec 003).
      const { id: failedId } = await ctx.prisma.source.create({
        data: {
          agentId,
          type: 'URL',
          url: 'https://docs.tienda.invalid/caida',
          status: 'FAILED',
          failureCode: 'FETCH_FAILED',
        },
      });
      await publish().expect(200);
      await removeSource(failedId).expect(204);
    });

    it('en un Borrador la última fuente Lista sí se puede quitar', async () => {
      const sourceId = await publishable();
      await removeSource(sourceId).expect(204);
    });

    it('el borrado espera al bloqueo de la fila del agente y cuenta las Listas después (sin carreras)', async () => {
      const first = await publishable();
      const second = await uploadAndProcess(catalog, 'otro.txt');
      await publish().expect(200);

      // Otra transacción (como un borrado simultáneo) bloquea la fila del agente.
      let release!: () => void;
      const released = new Promise<void>((resolve) => (release = resolve));
      let markLocked!: () => void;
      const locked = new Promise<void>((resolve) => (markLocked = resolve));
      const concurrent = ctx.prisma.$transaction(
        async (tx) => {
          await tx.$queryRaw`SELECT "id" FROM "agents" WHERE "id" = ${agentId} FOR UPDATE`;
          markLocked();
          await released;
          await tx.source.delete({ where: { id: first } });
        },
        { timeout: 10_000 },
      );
      await locked;

      let finished = false;
      const removal = removeSource(second).then((res) => {
        finished = true;
        return res;
      });
      await new Promise((resolve) => setTimeout(resolve, 300));
      expect(finished).toBe(false); // espera al bloqueo

      release();
      await concurrent;
      // Con la otra ya borrada, esta es la última Lista.
      expect((await removal).status).toBe(409);
      expect((await detail()).sources.map((s: { id: string }) => s.id)).toEqual(
        [second],
      );
    });
  });

  describe('privacidad (CA-21)', () => {
    it('otro admin recibe 404 al publicar o despublicar, sin efectos', async () => {
      await publishable();
      const other = await tokenFor(ctx, secondAdmin);

      expect((await publish(other).expect(404)).body.code).toBe('NOT_FOUND');
      await publish().expect(200);
      await unpublish(other).expect(404);
      expect((await detail()).status).toBe('PUBLISHED');
    });

    it('otro admin no puede quitar fuentes de un agente ajeno (404)', async () => {
      const sourceId = await publishable();
      const other = await tokenFor(ctx, secondAdmin);
      const { body } = await as(other)
        .delete(`/agents/${agentId}/sources/${sourceId}`)
        .expect(404);
      expect(body.message).toBe('No encontramos esta fuente');
    });

    it('un consumidor recibe 403', async () => {
      const consumer = await tokenFor(ctx, validConsumer);
      await publish(consumer).expect(403);
      await unpublish(consumer).expect(403);
    });
  });

  describe('agente Publicado que cambia (CA-19, RN-4.8)', () => {
    /** Simula que la fuente falló al volver a procesarla y el worker reanaliza. */
    const failAllSourcesAndReanalyze = async () => {
      await ctx.prisma.source.updateMany({
        where: { agentId },
        data: { status: 'FAILED', failureCode: 'FETCH_FAILED' },
      });
      await worker.requestAnalysis(agentId);
      await worker.runUntilIdle();
    };

    it('un Publicado sin fuentes Listas conserva su último conocimiento y necesita atención', async () => {
      await publishable();
      await publish().expect(200);
      const before = (await detail()).analysis;

      await failAllSourcesAndReanalyze();

      const body = await detail();
      expect(body.status).toBe('PUBLISHED');
      expect(body.analysis).toMatchObject({
        status: 'READY',
        summary: before.summary,
        productCount: 2,
        analyzedAt: before.analyzedAt,
      });
      expect(body.attention).toEqual(['NO_READY_SOURCES']);
      expect(await ctx.prisma.agentAnalysis.count({ where: { agentId } })).toBe(
        1,
      );
    });

    it('un Borrador en la misma situación sí pierde el análisis (003 CA-18)', async () => {
      await publishable();
      await failAllSourcesAndReanalyze();

      const body = await detail();
      expect(body.analysis.status).toBe('NONE');
      expect(body.attention).toEqual([]);
      expect(await ctx.prisma.agentAnalysis.count({ where: { agentId } })).toBe(
        0,
      );
    });

    it('cuando una fuente vuelve a estar Lista, el aviso desaparece y el conocimiento se renueva', async () => {
      await publishable();
      await publish().expect(200);
      await failAllSourcesAndReanalyze();

      await uploadAndProcess(catalog, 'nuevo.txt');

      const body = await detail();
      expect(body.attention).toEqual([]);
      expect(body.status).toBe('PUBLISHED');
    });

    it('al despublicarlo sin fuentes Listas se limpia el conocimiento viejo', async () => {
      await publishable();
      await publish().expect(200);
      await failAllSourcesAndReanalyze();

      const { body } = await unpublish().expect(200);
      expect(body.status).toBe('DRAFT');
      expect(body.analysis.status).toBe('PENDING'); // la app consulta hasta que termine
      expect(body.processing).toBe(true);

      await worker.runUntilIdle();
      const after = await detail();
      expect(after.analysis.status).toBe('NONE');
      expect(after.processing).toBe(false);
    });

    it('despublicar un agente sano no pide un análisis nuevo', async () => {
      await publishable();
      await publish().expect(200);

      const { body } = await unpublish().expect(200);
      expect(body.processing).toBe(false);
      expect(body.analysis.status).toBe('READY');
    });

    it('volver a la sugerencia Ventas sin moneda → necesita atención hasta elegirla', async () => {
      await describeAgent();
      await uploadAndProcess(catalogWithoutCurrency);
      await as(admin)
        .put(`/agents/${agentId}/type`, { type: 'INFORMATIVE' })
        .expect(200);
      await publish().expect(200); // Informativo: no exige moneda

      await as(admin)
        .put(`/agents/${agentId}/type`, { type: 'SUGGESTED' })
        .expect(200);
      expect((await detail()).attention).toEqual(['CURRENCY_MISSING']);
      expect((await listed()).attention).toEqual(['CURRENCY_MISSING']);

      await as(admin)
        .put(`/agents/${agentId}/currency`, { currency: 'GTQ' })
        .expect(200);
      expect((await detail()).attention).toEqual([]);
    });

    it('un análisis que falla definitivamente → necesita atención, con el conocimiento anterior', async () => {
      await publishable();
      await publish().expect(200);
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: {
          analysisStatus: 'FAILED',
          analysisFailureCode: 'AI_UNAVAILABLE',
        },
      });

      const body = await detail();
      expect(body.attention).toEqual(['ANALYSIS_FAILED']);
      expect(body.analysis.summary).not.toBeNull();
      expect(body.status).toBe('PUBLISHED');
    });

    it('no avisa mientras se vuelve a procesar todo', async () => {
      await publishable();
      await publish().expect(200);

      await as(admin).post(`/agents/${agentId}/reprocess`).expect(202);
      expect((await detail()).attention).toEqual([]);
      await worker.runUntilIdle();
      const body = await detail();
      expect(body.attention).toEqual([]);
      expect(body.status).toBe('PUBLISHED');
    });
  });
});
