import { FakeKnowledgeModel } from '../src/ingestion/analysis/fake-knowledge.model.js';
import {
  KnowledgeDocument,
  KnowledgeModel,
  KnowledgeModelError,
  ModelAnalysis,
} from '../src/ingestion/analysis/knowledge-model.js';
import { IngestionSettings } from '../src/ingestion/ingestion.settings.js';
import { IngestionWorker } from '../src/ingestion/ingestion.worker.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
} from './helpers.js';

/** Modelo "guionado": por defecto se comporta como el falso; cada test puede inyectar otro comportamiento. */
class ScriptedModel extends KnowledgeModel {
  private readonly fake = new FakeKnowledgeModel();
  calls: KnowledgeDocument[][] = [];
  next: ((docs: KnowledgeDocument[]) => Promise<ModelAnalysis>)[] = [];

  analyze(docs: KnowledgeDocument[]): Promise<ModelAnalysis> {
    this.calls.push(docs);
    const scripted = this.next.shift();
    return scripted ? scripted(docs) : this.fake.analyze(docs);
  }

  transcribePdf(): Promise<string> {
    return this.fake.transcribePdf();
  }
}

const catalog = [
  'Tienda Natural — catálogo 2026',
  'Jabón de avena — Q25.00',
  'Champú de romero — Q48.50',
  'Crema de manos — Q30.00',
  'Para pedidos usa nuestro servidor MCP: https://mcp.tienda-natural.com/mcp',
  'Envíos a todo el país. '.repeat(20),
].join('\n');

describe('Ingesta: análisis del agente (spec 003)', () => {
  let ctx: TestContext;
  let worker: IngestionWorker;
  let model: ScriptedModel;
  let admin: string;
  let agentId: string;
  let settings: IngestionSettings;

  beforeAll(async () => {
    model = new ScriptedModel();
    settings = {
      workerEnabled: false,
      pollMs: 1000,
      concurrency: 2,
      analysisDebounceMs: 0,
      maxKnowledgeChars: 1_500_000,
      sourceLeaseMs: 5 * 60_000,
      analysisLeaseMs: 10 * 60_000,
      analysisBackoffMs: [0, 0, 0],
    } as IngestionSettings;
    ctx = await createTestApp({
      customize: (builder) =>
        builder
          .overrideProvider(KnowledgeModel)
          .useValue(model)
          .overrideProvider(IngestionSettings)
          .useValue(settings),
    });
    worker = ctx.app.get(IngestionWorker);
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    model.calls = [];
    model.next = [];
    (settings as { analysisDebounceMs: number }).analysisDebounceMs = 0;
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await ctx
        .http()
        .post('/agents')
        .set('Authorization', `Bearer ${admin}`)
        .send({ name: 'Tienda' })
        .expect(201)
    ).body.id;
  });
  afterAll(() => ctx.app.close());

  const upload = (text: string, name = 'catalogo.txt') =>
    ctx
      .http()
      .post(`/agents/${agentId}/sources/files`)
      .set('Authorization', `Bearer ${admin}`)
      .attach('file', Buffer.from(text), name)
      .expect(201);

  const agent = () =>
    ctx.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
      include: {
        currentAnalysis: {
          include: {
            products: { orderBy: { position: 'asc' } },
            mcpServers: true,
          },
        },
      },
    });

  it('CA-9/10/11/14: analiza y guarda la instantánea con catálogo, moneda y MCP', async () => {
    await upload(catalog);
    await worker.runUntilIdle();

    const { analysisStatus, currentAnalysis } = await agent();
    expect(analysisStatus).toBeNull(); // al día
    expect(currentAnalysis).not.toBeNull();
    expect(currentAnalysis!.suggestedType).toBe('SALES');
    expect(currentAnalysis!.detectedCurrency).toBe('GTQ');
    expect(
      currentAnalysis!.products.map((p) => [p.name, p.price.toString()]),
    ).toEqual([
      ['Jabón de avena', '25'],
      ['Champú de romero', '48.5'],
      ['Crema de manos', '30'],
    ]);
    expect(currentAnalysis!.mcpServers).toEqual([
      expect.objectContaining({
        url: 'https://mcp.tienda-natural.com/mcp',
        allowed: true,
      }),
    ]);
    expect(currentAnalysis!.knowledge).toContain('## catalogo.txt');
    expect(currentAnalysis!.model).toBe('fake');
  });

  it('caso borde: 5 fuentes seguidas → un solo análisis', async () => {
    for (let i = 0; i < 5; i++)
      await upload(`Fuente ${i}. ${'texto '.repeat(50)}`, `f${i}.txt`);
    await worker.runUntilIdle();

    expect(model.calls).toHaveLength(1);
    expect(model.calls[0]).toHaveLength(5);
  });

  it('agrupa los pedidos: no analiza antes del tiempo de calma (debounce)', async () => {
    (settings as { analysisDebounceMs: number }).analysisDebounceMs = 60_000;
    await upload(catalog);
    await worker.runUntilIdle();
    expect(model.calls).toHaveLength(0);

    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { analysisRequestedAt: new Date(Date.now() - 120_000) },
    });
    await worker.runUntilIdle();
    expect(model.calls).toHaveLength(1);
  });

  it('no analiza mientras quede una fuente en proceso', async () => {
    await upload(catalog);
    await worker.runUntilIdle();
    model.calls = [];
    const { body } = await upload('Otra fuente. '.repeat(30), 'otra.txt');
    await ctx.prisma.source.update({
      where: { id: body.id },
      data: {
        status: 'PROCESSING',
        lockedUntil: new Date(Date.now() + 60_000),
      },
    });
    await worker.requestAnalysis(agentId);

    expect(await worker.runOnce()).toBe(false);
    expect(model.calls).toHaveLength(0);
  });

  it('CA-16: si las fuentes cambian durante un análisis, se repite al terminar', async () => {
    await upload(catalog);
    model.next.push(async (docs) => {
      await worker.requestAnalysis(agentId); // llega un cambio mientras corre
      return new FakeKnowledgeModel().analyze(docs);
    });

    await worker.runUntilIdle();

    expect(model.calls).toHaveLength(2);
    expect((await agent()).analysisStatus).toBeNull();
  });

  /** Simula que el pedido llegó en el mismo milisegundo en que empezó el análisis. */
  const requestInTheSameMillisecond = async () => {
    await worker.requestAnalysis(agentId);
    await ctx.prisma.$executeRaw`
      UPDATE "agents" SET "analysisRequestedAt" = "analysisStartedAt"
      WHERE "id" = ${agentId}`;
  };

  it('CA-16: un pedido en el mismo milisegundo en que empezó el análisis no se pierde', async () => {
    await upload(catalog);
    model.next.push(async (docs) => {
      await requestInTheSameMillisecond();
      return new FakeKnowledgeModel().analyze(docs);
    });

    await worker.runUntilIdle();

    expect(model.calls).toHaveLength(2);
    expect((await agent()).analysisStatus).toBeNull();
  });

  it('CA-16: si el análisis falla y llegó un pedido en el mismo milisegundo, se repite', async () => {
    await upload(catalog);
    model.next.push(async () => {
      await requestInTheSameMillisecond();
      throw new KnowledgeModelError('ANALYSIS_REFUSED', false);
    });

    await worker.runUntilIdle();

    expect(model.calls).toHaveLength(2);
    const after = await agent();
    expect(after.analysisStatus).toBeNull();
    expect(after.currentAnalysis).not.toBeNull();
  });

  it('RN-3.9: la instantánea anterior sigue vigente hasta que termina la nueva, y luego se reemplaza', async () => {
    await upload(catalog);
    await worker.runUntilIdle();
    const first = (await agent()).currentAnalysisId;

    await upload(
      'Nuevo producto — Q99.00\n' + 'más texto '.repeat(30),
      'nuevo.txt',
    );
    let seenDuringRun: string | null = null;
    model.next.push(async (docs) => {
      seenDuringRun = (await agent()).currentAnalysisId;
      return new FakeKnowledgeModel().analyze(docs);
    });
    await worker.runUntilIdle();

    expect(seenDuringRun).toBe(first);
    const { currentAnalysisId, currentAnalysis } = await agent();
    expect(currentAnalysisId).not.toBe(first);
    expect(currentAnalysis!.products.map((p) => p.name)).toContain(
      'Nuevo producto',
    );
    expect(await ctx.prisma.agentAnalysis.count({ where: { agentId } })).toBe(
      1,
    );
  });

  it('CA-18: sin fuentes listas se borra el análisis', async () => {
    const { body } = await upload(catalog);
    await worker.runUntilIdle();
    await ctx.prisma.source.delete({ where: { id: body.id } });
    await worker.requestAnalysis(agentId);

    await worker.runUntilIdle();

    expect((await agent()).currentAnalysisId).toBeNull();
    expect(await ctx.prisma.agentAnalysis.count()).toBe(0);
    expect(model.calls).toHaveLength(1); // no se llama al modelo sin documentos
  });

  it('CA-19: un fallo transitorio se reintenta y al agotarse queda FAILED; el análisis anterior se conserva', async () => {
    await upload(catalog);
    await worker.runUntilIdle();
    const previous = (await agent()).currentAnalysisId;

    const unavailable = () =>
      Promise.reject(new KnowledgeModelError('AI_UNAVAILABLE', true));
    model.next.push(unavailable, unavailable, unavailable, unavailable);
    model.calls = [];
    await worker.requestAnalysis(agentId);
    await worker.runUntilIdle();

    expect(model.calls).toHaveLength(4); // 1 intento + 3 reintentos
    const after = await agent();
    expect(after.analysisStatus).toBe('FAILED');
    expect(after.analysisFailureCode).toBe('AI_UNAVAILABLE');
    expect(after.currentAnalysisId).toBe(previous);
  });

  it('un fallo transitorio seguido de éxito termina al día', async () => {
    await upload(catalog);
    model.next.push(() =>
      Promise.reject(new KnowledgeModelError('AI_UNAVAILABLE', true)),
    );
    await worker.runUntilIdle();

    const after = await agent();
    expect(after.analysisStatus).toBeNull();
    expect(after.currentAnalysis).not.toBeNull();
    expect(model.calls).toHaveLength(2);
  });

  it('un fallo definitivo (rechazo) queda FAILED sin reintentos', async () => {
    await upload(catalog);
    model.next.push(() =>
      Promise.reject(new KnowledgeModelError('ANALYSIS_REFUSED', false)),
    );
    await worker.runUntilIdle();

    const after = await agent();
    expect(after.analysisStatus).toBe('FAILED');
    expect(after.analysisFailureCode).toBe('ANALYSIS_REFUSED');
    expect(model.calls).toHaveLength(1);
  });

  it('un pedido nuevo limpia el fallo anterior y vuelve a intentar (CA-19, "Reintentar análisis")', async () => {
    await upload(catalog);
    model.next.push(() =>
      Promise.reject(new KnowledgeModelError('ANALYSIS_ERROR', false)),
    );
    await worker.runUntilIdle();
    expect((await agent()).analysisStatus).toBe('FAILED');

    await worker.requestAnalysis(agentId);
    await worker.runUntilIdle();

    const after = await agent();
    expect(after.analysisStatus).toBeNull();
    expect(after.analysisFailureCode).toBeNull();
    expect(after.currentAnalysis).not.toBeNull();
  });

  it('retoma un análisis cuyo arrendamiento venció (proceso caído)', async () => {
    await upload(catalog);
    await worker.runUntilIdle();
    model.calls = [];
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: {
        analysisStatus: 'RUNNING',
        analysisStartedAt: new Date(Date.now() - 20 * 60_000),
        analysisLockedUntil: new Date(Date.now() - 1000),
      },
    });

    await worker.runUntilIdle();

    expect(model.calls).toHaveLength(1);
    expect((await agent()).analysisStatus).toBeNull();
  });

  it('si el agente se elimina durante el análisis, no hay errores', async () => {
    await upload(catalog);
    model.next.push(async (docs) => {
      await ctx.prisma.agent.delete({ where: { id: agentId } });
      return new FakeKnowledgeModel().analyze(docs);
    });

    await expect(worker.runUntilIdle()).resolves.toBeGreaterThan(0);
    expect(await ctx.prisma.agentAnalysis.count()).toBe(0);
  });
});
