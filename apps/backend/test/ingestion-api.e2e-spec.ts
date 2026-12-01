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
  'Crema de manos — Q30.00',
  'Aceite de coco — Q55.00',
  'Servidor MCP para pedidos: https://mcp.tienda-natural.com/mcp',
  'Envíos a todo el país. '.repeat(20),
].join('\n');

const catalogWithoutCurrency = [
  'Lista de precios',
  'Vela aromática, 12.50',
  'Difusor, 40',
  'texto '.repeat(50),
].join('\n');

const faq = [
  'Preguntas frecuentes',
  'Para cambiar tu contraseña abre Ajustes.',
  'texto '.repeat(60),
].join('\n');

describe('API de ingesta (spec 003)', () => {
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
    agentId = (await as(admin).post('/agents', { name: 'Tienda' }).expect(201))
      .body.id;
  });
  afterAll(() => ctx.app.close());

  function as(token: string) {
    const auth = (req: ReturnType<ReturnType<TestContext['http']>['get']>) =>
      req.set('Authorization', `Bearer ${token}`);
    return {
      get: (path: string) => auth(ctx.http().get(path)),
      post: (path: string, body: object = {}) =>
        auth(ctx.http().post(path)).send(body),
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
  const uploadAndProcess = async (text: string, name = 'catalogo.txt') => {
    const { body } = await as(admin).upload(text, name).expect(201);
    await worker.runUntilIdle();
    return body.id as string;
  };

  describe('detalle y lista', () => {
    it('antes del primer análisis: fuentes pendientes y análisis vacío', async () => {
      await as(admin).upload(catalog, 'catalogo.txt').expect(201);
      const body = await detail();
      expect(body.sources[0]).toMatchObject({
        status: 'PENDING',
        failureCode: null,
      });
      expect(body.processing).toBe(true);
      expect(body.analysis).toMatchObject({
        status: 'NONE',
        updating: false,
        summary: null,
      });
      expect(body.sources[0].extractedText).toBeUndefined();
    });

    it('CA-9/10/11/14: el análisis listo aparece con tipo, motivo, moneda, vista previa y MCP', async () => {
      await uploadAndProcess(catalog);
      const { analysis, processing, effectiveType } = await detail();

      expect(processing).toBe(false);
      expect(effectiveType).toBe('SALES');
      expect(analysis).toMatchObject({
        status: 'READY',
        updating: false,
        suggestedType: 'SALES',
        effectiveType: 'SALES',
        typeOverride: null,
        typeReason: 'Encontramos 4 productos con precio',
        detectedCurrency: 'GTQ',
        currency: 'GTQ',
        currencyRequired: false,
        productCount: 4,
      });
      expect(analysis.summary).toEqual(expect.any(String));
      expect(
        analysis.productsPreview.map((p: { name: string; price: string }) => [
          p.name,
          p.price,
        ]),
      ).toEqual([
        ['Jabón de avena', '25.00'],
        ['Champú de romero', '48.50'],
        ['Crema de manos', '30.00'],
      ]);
      expect(analysis.mcpServers).toEqual([
        {
          url: 'https://mcp.tienda-natural.com/mcp',
          description: expect.any(String),
          allowed: true,
          rejectionReason: null,
        },
      ]);
    });

    it('la lista muestra el tipo y si hay algo en proceso', async () => {
      await uploadAndProcess(catalog);
      let [summary] = (await as(admin).get('/agents').expect(200)).body;
      expect(summary).toMatchObject({
        effectiveType: 'SALES',
        processing: false,
      });

      await as(admin).upload(faq, 'faq.txt').expect(201);
      [summary] = (await as(admin).get('/agents').expect(200)).body;
      expect(summary.processing).toBe(true);
    });

    it('CA-10: documentación sin precios → Informativo con su motivo', async () => {
      await uploadAndProcess(faq, 'faq.txt');
      const { analysis } = await detail();
      expect(analysis).toMatchObject({
        effectiveType: 'INFORMATIVE',
        typeReason: 'No encontramos productos con precio',
        currencyRequired: false,
        productCount: 0,
      });
    });
  });

  it('CA-11: el catálogo completo con precios exactos', async () => {
    await uploadAndProcess(catalog);
    const { body } = await as(admin)
      .get(`/agents/${agentId}/catalog`)
      .expect(200);
    expect(body.currency).toBe('GTQ');
    expect(body.products).toHaveLength(4);
    expect(body.products[3]).toMatchObject({
      name: 'Aceite de coco',
      price: '55.00',
      possibleDuplicate: false,
    });
  });

  describe('tipo (CA-12, CA-13)', () => {
    it('Ventas → Informativo, y "Usar la sugerencia" lo deshace', async () => {
      await uploadAndProcess(catalog);

      let res = await as(admin)
        .put(`/agents/${agentId}/type`, { type: 'INFORMATIVE' })
        .expect(200);
      expect(res.body).toMatchObject({
        suggestedType: 'SALES',
        effectiveType: 'INFORMATIVE',
        typeOverride: 'INFORMATIVE',
      });

      res = await as(admin)
        .put(`/agents/${agentId}/type`, { type: 'SUGGESTED' })
        .expect(200);
      expect(res.body).toMatchObject({
        effectiveType: 'SALES',
        typeOverride: null,
      });
    });

    it('CA-13: un nuevo análisis respeta la elección de Informativo', async () => {
      await uploadAndProcess(catalog);
      await as(admin)
        .put(`/agents/${agentId}/type`, { type: 'INFORMATIVE' })
        .expect(200);

      await uploadAndProcess(
        'Más productos — Q10.00\n' + 'texto '.repeat(40),
        'mas.txt',
      );

      expect((await detail()).analysis).toMatchObject({
        suggestedType: 'SALES',
        effectiveType: 'INFORMATIVE',
      });
    });

    it('RN-0.1: no se puede pedir Ventas directamente', async () => {
      await as(admin)
        .put(`/agents/${agentId}/type`, { type: 'SALES' })
        .expect(400);
    });
  });

  describe('moneda (CA-21)', () => {
    it('Ventas sin moneda detectada → requerida; al elegirla deja de serlo', async () => {
      await uploadAndProcess(catalogWithoutCurrency, 'precios.csv');
      expect((await detail()).analysis).toMatchObject({
        effectiveType: 'SALES',
        currency: null,
        currencyRequired: true,
      });

      const res = await as(admin)
        .put(`/agents/${agentId}/currency`, { currency: 'USD' })
        .expect(200);
      expect(res.body).toMatchObject({
        currency: 'USD',
        currencyRequired: false,
        detectedCurrency: null,
      });
      expect(
        (await as(admin).get(`/agents/${agentId}/catalog`)).body.currency,
      ).toBe('USD');
    });

    it('permite corregir una moneda detectada', async () => {
      await uploadAndProcess(catalog);
      const res = await as(admin)
        .put(`/agents/${agentId}/currency`, { currency: 'USD' })
        .expect(200);
      expect(res.body).toMatchObject({
        detectedCurrency: 'GTQ',
        currency: 'USD',
      });
    });

    it('rechaza monedas fuera de la lista', async () => {
      const res = await as(admin)
        .put(`/agents/${agentId}/currency`, { currency: 'BTC' })
        .expect(400);
      expect(res.body.details.fields.currency).toEqual([
        'Elige una moneda de la lista',
      ]);
    });
  });

  describe('reintentos y reproceso', () => {
    it('CA-7: reintentar una fuente Con error la vuelve a procesar', async () => {
      const sourceId = await uploadAndProcess(faq, 'faq.txt');
      await ctx.prisma.source.update({
        where: { id: sourceId },
        data: { status: 'FAILED', failureCode: 'FETCH_FAILED' },
      });

      await as(admin)
        .post(`/agents/${agentId}/sources/${sourceId}/retry`)
        .expect(202);
      expect((await detail()).sources[0]).toMatchObject({
        status: 'PENDING',
        failureCode: null,
      });

      await worker.runUntilIdle();
      expect((await detail()).sources[0].status).toBe('READY');
    });

    it('solo se reintentan fuentes Con error; una inexistente da 404', async () => {
      const sourceId = await uploadAndProcess(faq, 'faq.txt');
      const res = await as(admin)
        .post(`/agents/${agentId}/sources/${sourceId}/retry`)
        .expect(409);
      expect(res.body.code).toBe('SOURCE_NOT_FAILED');
      await as(admin)
        .post(`/agents/${agentId}/sources/no-existe/retry`)
        .expect(404);
    });

    it('CA-17 + CA-16: "Volver a procesar todo" conserva el análisis vigente mientras actualiza', async () => {
      await uploadAndProcess(catalog);
      const before = await ctx.prisma.agent.findUniqueOrThrow({
        where: { id: agentId },
      });

      await as(admin).post(`/agents/${agentId}/reprocess`).expect(202);
      const during = await detail();
      expect(during.sources[0].status).toBe('PENDING');
      expect(during.analysis).toMatchObject({
        status: 'PENDING',
        updating: true,
        productCount: 4,
      });

      await worker.runUntilIdle();
      const after = await ctx.prisma.agent.findUniqueOrThrow({
        where: { id: agentId },
      });
      expect(after.currentAnalysisId).not.toBe(before.currentAnalysisId);
      expect((await detail()).analysis.status).toBe('READY');
    });

    it('CA-19: reintentar el análisis solo cuando falló', async () => {
      await uploadAndProcess(catalog);
      let res = await as(admin)
        .post(`/agents/${agentId}/analysis/retry`)
        .expect(409);
      expect(res.body.code).toBe('ANALYSIS_NOT_FAILED');

      await ctx.prisma.agent.update({
        where: { id: agentId },
        data: {
          analysisStatus: 'FAILED',
          analysisFailureCode: 'AI_UNAVAILABLE',
        },
      });
      expect((await detail()).analysis).toMatchObject({
        status: 'FAILED',
        failureCode: 'AI_UNAVAILABLE',
        updating: false,
      });

      res = await as(admin)
        .post(`/agents/${agentId}/analysis/retry`)
        .expect(202);
      expect((await detail()).analysis).toMatchObject({
        status: 'PENDING',
        failureCode: null,
      });
    });

    it('CA-16/CA-18: quitar una fuente vuelve a analizar; sin fuentes el análisis desaparece', async () => {
      const sourceId = await uploadAndProcess(catalog);
      await as(admin)
        .delete(`/agents/${agentId}/sources/${sourceId}`)
        .expect(204);
      expect((await detail()).analysis.updating).toBe(true);

      await worker.runUntilIdle();
      expect((await detail()).analysis).toMatchObject({
        status: 'NONE',
        summary: null,
        productCount: 0,
      });
    });
  });

  it('CA-20: otro admin recibe 404 en todo; un consumidor, 403', async () => {
    const sourceId = await uploadAndProcess(catalog);
    const other = await tokenFor(ctx, secondAdmin);
    const consumer = await tokenFor(ctx, validConsumer);

    const attempts = (token: string) => [
      as(token).get(`/agents/${agentId}/catalog`),
      as(token).post(`/agents/${agentId}/sources/${sourceId}/retry`),
      as(token).post(`/agents/${agentId}/reprocess`),
      as(token).post(`/agents/${agentId}/analysis/retry`),
      as(token).put(`/agents/${agentId}/type`, { type: 'INFORMATIVE' }),
      as(token).put(`/agents/${agentId}/currency`, { currency: 'USD' }),
    ];
    for (const res of await Promise.all(attempts(other)))
      expect(res.status).toBe(404);
    for (const res of await Promise.all(attempts(consumer)))
      expect(res.status).toBe(403);

    const agent = await ctx.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
    });
    expect(agent).toMatchObject({
      typeOverride: null,
      currencyOverride: null,
      analysisStatus: null,
    });
  });
});
