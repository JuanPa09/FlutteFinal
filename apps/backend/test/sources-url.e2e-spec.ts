import { AgentLimits } from '../src/agents/agent-limits.js';
import { DnsResolver } from '../src/core/security/url-safety-policy.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
} from './helpers.js';

/** DNS falso: sin red y con un dominio "trampa" que apunta a la red interna. */
class FakeDns extends DnsResolver {
  resolveAll(hostname: string): Promise<string[]> {
    return Promise.resolve(
      hostname === 'trampa.ejemplo.com' ? ['10.0.0.8'] : ['93.184.216.34'],
    );
  }
}

describe('Fuentes URL: POST /agents/:id/sources/urls (spec 002)', () => {
  let ctx: TestContext;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp({
      customize: (builder) =>
        builder
          .overrideProvider(DnsResolver)
          .useValue(new FakeDns())
          .overrideProvider(AgentLimits)
          .useValue({
            maxAgentsPerAdmin: 20,
            maxSourcesPerAgent: 3,
            maxUploadBytes: 1024,
          }),
    });
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await post(admin, '/agents', { name: 'Soporte SaaS' }).expect(201)
    ).body.id;
  });
  afterAll(() => ctx.app.close());

  function post(token: string, path: string, body: object) {
    return ctx
      .http()
      .post(path)
      .set('Authorization', `Bearer ${token}`)
      .send(body);
  }
  const addUrl = (url: string, token = admin, id = agentId) =>
    post(token, `/agents/${id}/sources/urls`, { url });

  it('agrega la URL normalizada como fuente pendiente (CA-19)', async () => {
    const res = await addUrl(
      '  HTTPS://Docs.Ejemplo.com/Guia#instalacion ',
    ).expect(201);
    expect(res.body).toMatchObject({
      type: 'URL',
      status: 'PENDING',
      url: 'https://docs.ejemplo.com/Guia',
      fileName: null,
      sizeBytes: null,
    });
    expect(res.body.storageKey).toBeUndefined();

    const agent = await ctx
      .http()
      .get(`/agents/${agentId}`)
      .set('Authorization', `Bearer ${admin}`)
      .expect(200);
    expect(agent.body.sourceCount).toBe(1);
    expect(agent.body.sources[0].url).toBe('https://docs.ejemplo.com/Guia');
  });

  it('CA-2: agregar una fuente actualiza la fecha del agente', async () => {
    const before = await ctx.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
    });
    await new Promise((r) => setTimeout(r, 10));
    await addUrl('https://docs.ejemplo.com').expect(201);
    const after = await ctx.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
    });
    expect(after.updatedAt.getTime()).toBeGreaterThan(
      before.updatedAt.getTime(),
    );
  });

  it.each(['no es una url', 'ftp://ejemplo.com/a', 'ejemplo.com', ''])(
    'CA-16: rechaza %j con el mensaje de la spec',
    async (url) => {
      const res = await addUrl(url).expect(400);
      expect(res.body.details.fields.url).toEqual([
        'Ingresa una URL válida (https://…)',
      ]);
    },
  );

  it.each([
    'http://localhost:3000/admin',
    'http://192.168.1.1',
    'http://169.254.169.254/latest/meta-data',
    'http://[::1]/',
    'https://trampa.ejemplo.com/docs',
    'https://usuario:clave@ejemplo.com',
  ])('CA-17: rechaza %s', async (url) => {
    const res = await addUrl(url).expect(422);
    expect(res.body).toMatchObject({
      code: 'URL_NOT_ALLOWED',
      message: 'Esta dirección no está permitida',
    });
  });

  it('CA-18: no duplica la misma URL escrita distinto', async () => {
    await addUrl('https://ejemplo.com/Docs').expect(201);
    const res = await addUrl('HTTPS://EJEMPLO.COM/Docs#otra').expect(409);
    expect(res.body).toMatchObject({
      code: 'URL_ALREADY_ADDED',
      message: 'Esta URL ya está agregada',
    });
  });

  it('CA-21: respeta el máximo de fuentes', async () => {
    for (const path of ['a', 'b', 'c'])
      await addUrl(`https://ejemplo.com/${path}`).expect(201);
    const res = await addUrl('https://ejemplo.com/d').expect(409);
    expect(res.body).toMatchObject({
      code: 'SOURCE_LIMIT_REACHED',
      details: { max: 3 },
    });
  });

  it('CA-22: no permite agregar fuentes al agente de otro admin', async () => {
    const other = await tokenFor(ctx, secondAdmin);
    const res = await addUrl('https://ejemplo.com', other).expect(404);
    expect(res.body.code).toBe('NOT_FOUND');
    expect(await ctx.prisma.source.count()).toBe(0);
  });
});
