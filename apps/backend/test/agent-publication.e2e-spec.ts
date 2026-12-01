import { IngestionWorker } from '../src/ingestion/ingestion.worker.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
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
        warnings: { failedSources: 0, pendingMcpServers: 0 },
        publishedAt: null,
        attention: [],
      });
    });

    it('RN-4.4: con descripción, conocimiento y moneda se puede publicar; los MCP solo avisan (CA-15)', async () => {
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
      expect(body.publication.warnings).toEqual({
        failedSources: 0,
        pendingMcpServers: 1,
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
      // La publicación por API llega en la T5; aquí solo se prueban las vistas.
      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: { status: 'PUBLISHED', publishedAt: new Date() },
      });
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
});
