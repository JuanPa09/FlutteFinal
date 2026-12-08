import { seedAgent } from './catalog-helpers.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Spec 011, plan §5: catálogo vigente y correcciones del admin. */
describe('Corrección del catálogo (e2e)', () => {
  let ctx: TestContext;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Miel del Valle',
      detectedCurrency: 'GTQ',
      products: [
        { name: 'Miel de abeja 500 g', price: '60.00' },
        { name: 'Polen', price: '45.00' },
        { name: 'Miel de Abeja 500 g', price: '65.00' },
        { name: 'Propóleo', price: '50.00' },
      ],
    });
  });

  const get = (token = admin, agent = agentId) =>
    ctx
      .http()
      .get(`/agents/${agent}/catalog`)
      .set('Authorization', `Bearer ${token}`);

  const patch = (body: object, token = admin, agent = agentId) =>
    ctx
      .http()
      .patch(`/agents/${agent}/catalog/items`)
      .set('Authorization', `Bearer ${token}`)
      .send(body);

  const item = (body: { items: { key: string }[] }, key: string) =>
    body.items.find((i) => i.key === key);

  it('CA-1, CA-7: el catálogo vigente agrupa los duplicados y resume lo pendiente', async () => {
    const { body } = await get().expect(200);
    expect(body.currency).toBe('GTQ');
    expect(body.items.map((i: { key: string }) => i.key)).toEqual([
      'miel de abeja 500 g',
      'polen',
      'propoleo',
    ]);
    expect(body.items[0]).toEqual({
      key: 'miel de abeja 500 g',
      name: 'Miel de abeja 500 g',
      price: null,
      documentPrices: ['60.00', '65.00'],
      corrected: false,
      withdrawn: false,
      review: 'DUPLICATE',
      currency: null,
      description: null,
      uses: null,
      precautions: null,
    });
    expect(body.waiting).toEqual([]);
    expect(body.summary).toEqual({
      offered: 3,
      duplicates: 1,
      conflicts: 0,
      waiting: 0,
    });
  });

  it('CA-3, CA-2: corregir un precio lo vuelve el vigente y conserva el del documento', async () => {
    const { body } = await patch({ key: 'polen', price: '42.5' }).expect(200);
    expect(item(body, 'polen')).toMatchObject({
      price: '42.50',
      documentPrices: ['45.00'],
      corrected: true,
      review: 'NONE',
    });
    // Se guarda: otra lectura lo ve igual.
    expect(item((await get().expect(200)).body, 'polen')).toMatchObject({
      price: '42.50',
    });
  });

  it.each([
    ['cero', '0'],
    ['cero con decimales', '0.00'],
    ['negativo', '-5'],
    ['más de 2 decimales', '4.555'],
    ['texto', 'cuarenta'],
    ['con coma', '45,50'],
    ['1.000.000.000', '1000000000'],
    ['un número, no texto', 45],
  ])('CA-4: un precio %s → 400 sin guardar', async (_, price) => {
    const res = await patch({ key: 'polen', price }).expect(400);
    expect(res.body).toMatchObject({
      code: 'VALIDATION_ERROR',
      details: {
        fields: {
          price: expect.arrayContaining([
            'El precio debe ser mayor que 0 y tener hasta 2 decimales',
          ]),
        },
      },
    });
    expect(await ctx.prisma.productCorrection.count()).toBe(0);
  });

  it('CA-4: el máximo permitido sí se guarda', async () => {
    const { body } = await patch({
      key: 'polen',
      price: '999999999.99',
    }).expect(200);
    expect(item(body, 'polen')!).toMatchObject({ price: '999999999.99' });
  });

  it('CA-5: "Usar el precio del documento" quita la corrección y borra la fila vacía', async () => {
    await patch({ key: 'polen', price: '42.00' }).expect(200);
    const { body } = await patch({ key: 'polen', price: null }).expect(200);
    expect(item(body, 'polen')).toMatchObject({
      price: '45.00',
      corrected: false,
    });
    expect(await ctx.prisma.productCorrection.count()).toBe(0);
  });

  it('CA-8: elegir el precio de un duplicado deja un solo producto con ese precio', async () => {
    const { body } = await patch({
      key: 'miel de abeja 500 g',
      price: '65.00',
    }).expect(200);
    expect(item(body, 'miel de abeja 500 g')).toMatchObject({
      price: '65.00',
      review: 'NONE',
    });
    expect(body.summary.duplicates).toBe(0);
    const saved = await ctx.prisma.productCorrection.findFirstOrThrow();
    expect(saved.documentPrices).toEqual(['60.00', '65.00']);
  });

  it('CA-10: retirar y volver a ofrecer', async () => {
    let { body } = await patch({ key: 'polen', withdrawn: true }).expect(200);
    expect(item(body, 'polen')).toMatchObject({
      withdrawn: true,
      price: '45.00',
    });
    expect(body.summary.offered).toBe(2);

    ({ body } = await patch({ key: 'polen', withdrawn: false }).expect(200));
    expect(item(body, 'polen')).toMatchObject({ withdrawn: false });
    expect(await ctx.prisma.productCorrection.count()).toBe(0);
  });

  it('retirar conserva la corrección de precio, y al revés', async () => {
    await patch({ key: 'polen', price: '40.00' }).expect(200);
    await patch({ key: 'polen', withdrawn: true }).expect(200);
    const { body } = await patch({ key: 'polen', price: null }).expect(200);
    expect(item(body, 'polen')).toMatchObject({
      withdrawn: true,
      corrected: false,
    });
  });

  it('CA-11, RN-11.5: no se puede retirar el último producto ofrecido de un agente de Ventas', async () => {
    await patch({ key: 'polen', withdrawn: true }).expect(200);
    await patch({ key: 'propoleo', withdrawn: true }).expect(200);
    const res = await patch({
      key: 'miel de abeja 500 g',
      withdrawn: true,
    }).expect(409);
    expect(res.body).toMatchObject({
      code: 'LAST_PRODUCT',
      message:
        'No puedes retirar el último producto. Si ya no quieres vender, cambia el agente a Informativo.',
    });
    // Volver a retirar uno ya retirado no cambia nada.
    await patch({ key: 'polen', withdrawn: true }).expect(200);
  });

  it('RN-11.5: retiros simultáneos no dejan el catálogo vacío', async () => {
    const keys = Array.from({ length: 8 }, (_, i) => `jabon ${i}`);
    const many = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones',
      products: keys.map((key) => ({ name: key, price: '10.00' })),
    });
    const results = await Promise.all(
      keys.map((key) => patch({ key, withdrawn: true }, admin, many)),
    );
    const statuses = results.map((r) => r.status);
    expect(statuses.filter((s) => s === 200)).toHaveLength(7);
    expect(statuses.filter((s) => s === 409)).toHaveLength(1);
    expect((await get(admin, many).expect(200)).body.summary.offered).toBe(1);
  });

  it('CA-11: en un agente Informativo sí se puede retirar todo', async () => {
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { typeOverride: 'INFORMATIVE' },
    });
    for (const key of ['polen', 'propoleo', 'miel de abeja 500 g']) {
      await patch({ key, withdrawn: true }).expect(200);
    }
  });

  it('CA-14: una corrección en espera solo se puede descartar', async () => {
    await patch({ key: 'polen', price: '40.00' }).expect(200);
    await ctx.prisma.product.deleteMany({ where: { name: 'Polen' } });

    let { body } = await get().expect(200);
    expect(body.waiting).toEqual([
      { key: 'polen', name: 'Polen', price: '40.00', withdrawn: false },
    ]);
    expect(body.summary.waiting).toBe(1);

    for (const change of [{ price: '41.00' }, { withdrawn: true }]) {
      const res = await patch({ key: 'polen', ...change }).expect(409);
      expect(res.body.code).toBe('PRODUCT_NOT_IN_DOCUMENT');
    }
    ({ body } = await patch({
      key: 'polen',
      price: null,
      withdrawn: false,
    }).expect(200));
    expect(body.waiting).toEqual([]);
    expect(await ctx.prisma.productCorrection.count()).toBe(0);
  });

  it('una clave que no está en el catálogo → 404', async () => {
    const res = await patch({ key: 'chocolate', price: '10.00' }).expect(404);
    expect(res.body).toMatchObject({
      code: 'PRODUCT_NOT_FOUND',
      message: 'Este producto ya no está en el catálogo',
    });
  });

  it.each([
    ['sin cambios', { key: 'polen' }],
    ['sin clave', { price: '10.00' }],
    ['con un campo desconocido', { key: 'polen', price: '10.00', name: 'x' }],
    ['con withdrawn que no es booleano', { key: 'polen', withdrawn: 'sí' }],
  ])('un pedido %s → 400', async (_, body) => {
    const res = await patch(body).expect(400);
    expect(res.body.code).toBe('VALIDATION_ERROR');
  });

  it('un agente sin análisis tiene el catálogo vacío', async () => {
    await ctx.prisma.agent.update({
      where: { id: agentId },
      data: { currentAnalysisId: null },
    });
    const { body } = await get().expect(200);
    expect(body).toMatchObject({
      items: [],
      summary: { offered: 0 },
    });
  });

  it('CA-18: solo el admin dueño', async () => {
    const other = await tokenFor(ctx, secondAdmin);
    expect((await get(other).expect(404)).body.message).toBe(
      'No encontramos este agente',
    );
    await patch({ key: 'polen', price: '1.00' }, other).expect(404);
    const consumer = await tokenFor(ctx, validConsumer);
    await get(consumer).expect(403);
    await patch({ key: 'polen', price: '1.00' }, consumer).expect(403);
    await ctx.http().get(`/agents/${agentId}/catalog`).expect(401);
    expect(await ctx.prisma.productCorrection.count()).toBe(0);
  });

  it('las correcciones se borran con el agente', async () => {
    await patch({ key: 'polen', price: '40.00' }).expect(200);
    await ctx.prisma.agent.delete({ where: { id: agentId } });
    expect(await ctx.prisma.productCorrection.count()).toBe(0);
  });
});
