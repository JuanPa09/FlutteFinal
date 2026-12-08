import { IngestionWorker } from '../src/ingestion/ingestion.worker.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
} from './helpers.js';

const doc = (...lines: string[]) =>
  [
    'Catálogo de la tienda',
    ...lines,
    'Envíos a todo el país. '.repeat(20),
  ].join('\n');

/**
 * Spec 011: las correcciones sobreviven a un análisis nuevo (CA-12 a CA-15), con el worker y
 * el modelo falso; y la atención del agente (RN-11.7).
 */
describe('Corrección del catálogo a través de un nuevo análisis (e2e)', () => {
  let ctx: TestContext;
  let worker: IngestionWorker;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
    worker = ctx.app.get(IngestionWorker);
  });
  afterAll(() => ctx.app.close());

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await ctx
        .http()
        .post('/agents')
        .set('Authorization', `Bearer ${admin}`)
        .send({ name: 'Tienda', description: 'Velas y jabones' })
        .expect(201)
    ).body.id;
  });

  const auth = <T extends { set: (k: string, v: string) => T }>(req: T) =>
    req.set('Authorization', `Bearer ${admin}`);

  const upload = async (text: string) => {
    const { body } = await auth(
      ctx.http().post(`/agents/${agentId}/sources/files`),
    )
      .attach('file', Buffer.from(text), 'catalogo.txt')
      .expect(201);
    return body.id as string;
  };

  /** Reemplaza la documentación del agente y espera a que termine el análisis. */
  const replaceDocumentation = async (text: string) => {
    const old = await ctx.prisma.source.findMany({ where: { agentId } });
    await upload(text);
    // Un Publicado no puede quedarse sin fuentes Listas (004): primero se procesa la nueva.
    await worker.runUntilIdle();
    for (const source of old) {
      await auth(
        ctx.http().delete(`/agents/${agentId}/sources/${source.id}`),
      ).expect(204);
    }
    await worker.runUntilIdle();
  };

  const patch = (body: object) =>
    auth(ctx.http().patch(`/agents/${agentId}/catalog/items`))
      .send(body)
      .expect(200);

  const catalog = async () =>
    (await auth(ctx.http().get(`/agents/${agentId}/catalog`)).expect(200)).body;
  const detail = async () =>
    (await auth(ctx.http().get(`/agents/${agentId}`)).expect(200)).body;
  const listed = async () =>
    (await auth(ctx.http().get('/agents')).expect(200)).body.find(
      (a: { id: string }) => a.id === agentId,
    );
  const item = (body: { items: { key: string }[] }, key: string) =>
    body.items.find((i) => i.key === key);
  const publish = () =>
    ctx.prisma.agent.update({
      where: { id: agentId },
      data: { status: 'PUBLISHED', publishedAt: new Date() },
    });

  it('CA-12 a CA-15, RN-11.7: las correcciones se reaplican, avisan y vuelven', async () => {
    await upload(
      doc('Vela — Q50.00', 'Jabón — Q25.00', 'Miel — Q60.00', 'Polen — Q45.00'),
    );
    await worker.runUntilIdle();
    await patch({ key: 'vela', price: '45.00' });
    await patch({ key: 'jabon', withdrawn: true });
    await patch({ key: 'miel', price: '58.00' });
    await publish();
    expect((await detail()).attention).toEqual([]);

    // La documentación cambia: Vela sube, Miel desaparece y Polen aparece con dos precios.
    await replaceDocumentation(
      doc(
        'Vela — Q55.00',
        'Jabón — Q25.00',
        'Polen — Q45.00',
        'Polen — Q48.00',
      ),
    );
    let body = await catalog();
    expect(item(body, 'vela')).toMatchObject({
      price: '45.00',
      documentPrices: ['55.00'],
      review: 'CONFLICT',
    }); // CA-13, RN-11.8
    expect(item(body, 'jabon')).toMatchObject({ withdrawn: true }); // CA-12
    expect(item(body, 'polen')).toMatchObject({
      price: null,
      review: 'DUPLICATE',
    });
    expect(body.waiting).toEqual([
      { key: 'miel', name: 'Miel', price: '58.00', withdrawn: false },
    ]); // CA-14

    const { analysis, attention, publication } = await detail();
    expect(analysis.catalogReview).toEqual({
      duplicates: 1,
      conflicts: 1,
      waiting: 1,
    });
    expect(analysis.productsPreview.map((p: { key: string }) => p.key)).toEqual(
      ['vela', 'jabon', 'polen'],
    );
    expect(attention).toEqual(['CATALOG_REVIEW']);
    expect(publication.warnings.catalogReview).toBe(2);
    expect((await listed()).attention).toEqual(['CATALOG_REVIEW']);

    // "Mantener mi precio" y "Elegir el precio" resuelven lo pendiente.
    await patch({ key: 'vela', price: '45.00' });
    body = (await patch({ key: 'polen', price: '48.00' })).body;
    expect(body.summary).toMatchObject({ duplicates: 0, conflicts: 0 });
    expect((await detail()).attention).toEqual([]);

    // CA-14: Miel vuelve y su corrección en espera se aplica sola.
    await replaceDocumentation(
      doc('Vela — Q55.00', 'Jabón — Q25.00', 'Polen — Q48.00', 'Miel — Q60.00'),
    );
    body = await catalog();
    expect(body.waiting).toEqual([]);
    expect(item(body, 'miel')).toMatchObject({
      price: '58.00',
      corrected: true,
      review: 'NONE',
    });
    // CA-15: Polen se resolvió con Q48 y el documento ya solo dice Q48.
    expect(item(body, 'polen')).toMatchObject({
      price: '48.00',
      review: 'NONE',
    });
  });

  it('CA-15: un duplicado resuelto que trae un precio nuevo vuelve a revisión', async () => {
    await upload(doc('Miel — Q60.00', 'Miel — Q65.00', 'Polen — Q45.00'));
    await worker.runUntilIdle();
    await patch({ key: 'miel', price: '65.00' });
    await replaceDocumentation(
      doc('Miel — Q60.00', 'Miel — Q65.00', 'Miel — Q70.00', 'Polen — Q45.00'),
    );
    expect(item(await catalog(), 'miel')).toMatchObject({
      price: '65.00',
      documentPrices: ['60.00', '65.00', '70.00'],
      review: 'CONFLICT',
    });
  });

  it('§6: un análisis que deja solo productos retirados → NO_PRODUCTS_OFFERED', async () => {
    await upload(doc('Vela — Q50.00', 'Jabón — Q25.00'));
    await worker.runUntilIdle();
    await patch({ key: 'jabon', withdrawn: true });
    await publish();
    await replaceDocumentation(doc('Jabón — Q25.00'));
    expect((await catalog()).summary.offered).toBe(0);
    expect((await detail()).attention).toEqual(['NO_PRODUCTS_OFFERED']);
    // Volver a ofrecerlo lo resuelve.
    await patch({ key: 'jabon', withdrawn: false });
    expect((await detail()).attention).toEqual([]);
  });

  it('RN-11.6: corregir no dispara un análisis ni cambia el tipo sugerido', async () => {
    await upload(doc('Vela — Q50.00', 'Jabón — Q25.00'));
    await worker.runUntilIdle();
    const before = await ctx.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
    });
    await patch({ key: 'vela', price: '45.00' });
    await patch({ key: 'jabon', withdrawn: true });
    const after = await ctx.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
    });
    expect(after.analysisStatus).toBe(before.analysisStatus);
    expect(after.analysisRequestedAt).toEqual(before.analysisRequestedAt);
    expect(after.currentAnalysisId).toBe(before.currentAnalysisId);
    expect((await detail()).analysis.suggestedType).toBe('SALES');
  });

  it('caso borde: corregir mientras se actualiza se aplica también al resultado nuevo', async () => {
    await upload(doc('Vela — Q50.00'));
    await worker.runUntilIdle();
    await upload(doc('Jabón — Q25.00'));
    expect((await detail()).processing).toBe(true);
    await patch({ key: 'vela', price: '45.00' });
    await worker.runUntilIdle();
    const body = await catalog();
    expect(item(body, 'vela')).toMatchObject({ price: '45.00' });
    expect(item(body, 'jabon')).toMatchObject({ price: '25.00' });
  });

  it('caso borde: sin análisis, las correcciones se conservan por si el producto vuelve', async () => {
    const id = await upload(doc('Vela — Q50.00'));
    await worker.runUntilIdle();
    await patch({ key: 'vela', price: '45.00' });
    await auth(ctx.http().delete(`/agents/${agentId}/sources/${id}`)).expect(
      204,
    );
    await worker.runUntilIdle();
    expect(await ctx.prisma.productCorrection.count()).toBe(1);
    await upload(doc('Vela — Q50.00'));
    await worker.runUntilIdle();
    expect(item(await catalog(), 'vela')).toMatchObject({ price: '45.00' });
  });
});
