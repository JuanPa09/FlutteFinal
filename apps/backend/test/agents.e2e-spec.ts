import { AgentLimits } from '../src/agents/agent-limits.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

describe('Agentes (spec 002)', () => {
  let ctx: TestContext;
  let admin: string;

  beforeAll(async () => {
    ctx = await createTestApp({
      customize: (builder) =>
        builder.overrideProvider(AgentLimits).useValue({
          maxAgentsPerAdmin: 3,
          maxSourcesPerAgent: 3,
          maxUploadBytes: 1024 * 1024,
        }),
    });
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
  });
  afterAll(() => ctx.app.close());

  const as = (token: string) => ({
    get: (path: string) =>
      ctx.http().get(path).set('Authorization', `Bearer ${token}`),
    post: (path: string, body: object) =>
      ctx.http().post(path).set('Authorization', `Bearer ${token}`).send(body),
    patch: (path: string, body: object) =>
      ctx.http().patch(path).set('Authorization', `Bearer ${token}`).send(body),
    delete: (path: string) =>
      ctx.http().delete(path).set('Authorization', `Bearer ${token}`),
  });

  const createAgent = async (
    token: string,
    name: string,
    description?: string,
  ) =>
    (await as(token).post('/agents', { name, description }).expect(201)).body;

  describe('lista (CA-1, CA-2, CA-3)', () => {
    it('CA-3: sin agentes devuelve una lista vacía', async () => {
      const res = await as(admin).get('/agents').expect(200);
      expect(res.body).toEqual([]);
    });

    it('CA-1/CA-2: muestra nombre, estado y fuentes, ordenada por última modificación', async () => {
      const a = await createAgent(admin, 'Tienda');
      await createAgent(admin, 'Soporte');
      await as(admin)
        .patch(`/agents/${a.id}`, { description: 'Actualizado' })
        .expect(200);

      const res = await as(admin).get('/agents').expect(200);
      expect(res.body.map((x: { name: string }) => x.name)).toEqual([
        'Tienda',
        'Soporte',
      ]);
      expect(res.body[0]).toMatchObject({ status: 'DRAFT', sourceCount: 0 });
    });

    it('CA-22: solo muestra los agentes propios', async () => {
      await createAgent(admin, 'Tienda');
      const other = await tokenFor(ctx, secondAdmin);
      const res = await as(other).get('/agents').expect(200);
      expect(res.body).toEqual([]);
    });
  });

  describe('crear (CA-5, CA-6, CA-7, CA-10)', () => {
    it('CA-6: nace en Borrador, con datos limpios y sin fuentes', async () => {
      const agent = await createAgent(
        admin,
        '  Asistente Tienda  ',
        '  Catálogo 2026  ',
      );
      expect(agent).toMatchObject({
        id: expect.any(String),
        name: 'Asistente Tienda',
        description: 'Catálogo 2026',
        status: 'DRAFT',
        sourceCount: 0,
        sources: [],
      });
    });

    it('una descripción vacía se guarda como null', async () => {
      expect(
        (await createAgent(admin, 'Tienda', '   ')).description,
      ).toBeNull();
    });

    it.each([
      ['nombre corto', { name: 'Ab' }, 'name'],
      ['nombre largo', { name: 'x'.repeat(61) }, 'name'],
      ['sin nombre', {}, 'name'],
      [
        'descripción larga',
        { name: 'Tienda', description: 'x'.repeat(301) },
        'description',
      ],
    ])('CA-5: rechaza %s', async (_label, body, field) => {
      const res = await as(admin).post('/agents', body).expect(400);
      expect(res.body.details.fields[field]).toBeDefined();
    });

    it('CA-7: nombre repetido sin distinguir mayúsculas', async () => {
      await createAgent(admin, 'Tienda Natural');
      const res = await as(admin)
        .post('/agents', { name: ' TIENDA natural ' })
        .expect(409);
      expect(res.body).toMatchObject({
        code: 'AGENT_NAME_TAKEN',
        message: 'Ya tienes un agente con ese nombre',
      });
    });

    it('CA-7: otro admin puede usar el mismo nombre', async () => {
      await createAgent(admin, 'Tienda');
      await createAgent(await tokenFor(ctx, secondAdmin), 'Tienda');
    });

    it('CA-7: dos creaciones simultáneas con el mismo nombre → una sola gana', async () => {
      const results = await Promise.all([
        as(admin).post('/agents', { name: 'Duplicado' }),
        as(admin).post('/agents', { name: 'duplicado' }),
      ]);
      expect(results.map((r) => r.status).sort((a, b) => a - b)).toEqual([
        201, 409,
      ]);
    });

    it('CA-10: no permite superar el máximo de agentes', async () => {
      for (const name of ['Uno', 'Dos', 'Tres']) await createAgent(admin, name);
      const res = await as(admin)
        .post('/agents', { name: 'Cuatro' })
        .expect(409);
      expect(res.body).toMatchObject({
        code: 'AGENT_LIMIT_REACHED',
        details: { max: 3 },
      });
    });
  });

  describe('editar (CA-8)', () => {
    it('actualiza nombre y descripción', async () => {
      const agent = await createAgent(admin, 'Tienda', 'Vieja');
      const res = await as(admin)
        .patch(`/agents/${agent.id}`, {
          name: 'Tienda Natural',
          description: '',
        })
        .expect(200);
      expect(res.body).toMatchObject({
        name: 'Tienda Natural',
        description: null,
      });
    });

    it('puede cambiar solo las mayúsculas de su propio nombre', async () => {
      const agent = await createAgent(admin, 'tienda');
      await as(admin)
        .patch(`/agents/${agent.id}`, { name: 'Tienda' })
        .expect(200);
    });

    it('rechaza el nombre de otro agente propio', async () => {
      await createAgent(admin, 'Tienda');
      const other = await createAgent(admin, 'Soporte');
      const res = await as(admin)
        .patch(`/agents/${other.id}`, { name: 'TIENDA' })
        .expect(409);
      expect(res.body.code).toBe('AGENT_NAME_TAKEN');
    });

    it('aplica las mismas validaciones', async () => {
      const agent = await createAgent(admin, 'Tienda');
      await as(admin).patch(`/agents/${agent.id}`, { name: 'x' }).expect(400);
    });
  });

  describe('eliminar (CA-9, RN-2.9)', () => {
    it('elimina el agente de forma permanente', async () => {
      const agent = await createAgent(admin, 'Tienda');
      await as(admin).delete(`/agents/${agent.id}`).expect(204);
      await as(admin).get(`/agents/${agent.id}`).expect(404);
      expect((await as(admin).get('/agents')).body).toEqual([]);
    });

    it('RN-2.9: no elimina un agente publicado', async () => {
      const agent = await createAgent(admin, 'Tienda');
      await ctx.prisma.agent.update({
        where: { id: agent.id },
        data: { status: 'PUBLISHED' },
      });
      const res = await as(admin).delete(`/agents/${agent.id}`).expect(409);
      expect(res.body.code).toBe('AGENT_PUBLISHED');
    });
  });

  describe('privacidad (CA-22)', () => {
    it('otro admin recibe 404 al ver, editar o eliminar un agente ajeno', async () => {
      const agent = await createAgent(admin, 'Tienda');
      const other = await tokenFor(ctx, secondAdmin);

      for (const res of [
        await as(other).get(`/agents/${agent.id}`),
        await as(other).patch(`/agents/${agent.id}`, { name: 'Robado' }),
        await as(other).delete(`/agents/${agent.id}`),
      ]) {
        expect(res.status).toBe(404);
        expect(res.body.code).toBe('NOT_FOUND');
      }
      // El agente sigue intacto.
      expect(
        (await as(admin).get(`/agents/${agent.id}`).expect(200)).body.name,
      ).toBe('Tienda');
    });

    it('un agente inexistente responde igual que uno ajeno', async () => {
      const res = await as(admin).get('/agents/no-existe').expect(404);
      expect(res.body.code).toBe('NOT_FOUND');
    });

    it('un consumidor recibe 403 y sin sesión 401', async () => {
      const consumer = await tokenFor(ctx, validConsumer);
      await as(consumer).get('/agents').expect(403);
      await as(consumer).post('/agents', { name: 'Tienda' }).expect(403);
      await ctx.http().get('/agents').expect(401);
    });
  });
});
