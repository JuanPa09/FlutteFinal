import { minutesAgo, seedAgent } from './catalog-helpers.js';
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
  fullName: 'Luis Gómez',
  email: 'luis@ejemplo.com',
};

describe('Favoritos (spec 005)', () => {
  let ctx: TestContext;
  let consumer: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    await tokenFor(ctx, validAdmin);
    consumer = await tokenFor(ctx, validConsumer);
  });
  afterAll(() => ctx.app.close());

  const auth = (token: string) => `Bearer ${token}`;
  const mark = (id: string, token = consumer) =>
    ctx
      .http()
      .put(`/catalog/favorites/${id}`)
      .set('Authorization', auth(token));
  const unmark = (id: string, token = consumer) =>
    ctx
      .http()
      .delete(`/catalog/favorites/${id}`)
      .set('Authorization', auth(token));
  const list = async (token = consumer) =>
    (
      await ctx
        .http()
        .get('/catalog/favorites')
        .set('Authorization', auth(token))
        .expect(200)
    ).body as { id: string; name: string; available: boolean }[];
  const seed = (name: string, extra = {}) =>
    seedAgent(ctx.prisma, validAdmin.email, { name, ...extra });
  const setStatus = (id: string, status: 'DRAFT' | 'PUBLISHED') =>
    ctx.prisma.agent.update({ where: { id }, data: { status } });

  it('CA-12: marcar y desmarcar; ambos son idempotentes', async () => {
    const id = await seed('Jabones');

    await mark(id).expect(204);
    await mark(id).expect(204); // doble toque: no duplica
    expect((await list()).map((f) => f.name)).toEqual(['Jabones']);
    expect(await ctx.prisma.favorite.count()).toBe(1);

    await unmark(id).expect(204);
    await unmark(id).expect(204);
    expect(await list()).toEqual([]);
  });

  it('CA-12: se refleja en Explorar y en la ficha (isFavorite)', async () => {
    const id = await seed('Jabones');
    await mark(id).expect(204);

    const explore = await ctx
      .http()
      .get('/catalog/agents')
      .set('Authorization', auth(consumer))
      .expect(200);
    expect(explore.body.items[0].isFavorite).toBe(true);
    const detail = await ctx
      .http()
      .get(`/catalog/agents/${id}`)
      .set('Authorization', auth(consumer))
      .expect(200);
    expect(detail.body.isFavorite).toBe(true);
  });

  it('CA-13: del más reciente al más antiguo', async () => {
    const a = await seed('Primero', { publishedAt: minutesAgo(5) });
    const b = await seed('Segundo', { publishedAt: minutesAgo(1) });
    await mark(b).expect(204);
    await mark(a).expect(204);
    // Fechas explícitas: dos marcas pueden caer en el mismo milisegundo.
    await ctx.prisma.favorite.updateMany({
      where: { agentId: b },
      data: { createdAt: minutesAgo(2) },
    });
    await ctx.prisma.favorite.updateMany({
      where: { agentId: a },
      data: { createdAt: minutesAgo(1) },
    });
    // El orden es el de marcado, no el de publicación.
    expect((await list()).map((f) => f.name)).toEqual(['Primero', 'Segundo']);
  });

  it('CA-14: un favorito despublicado queda, no disponible y sin detalles; se puede quitar', async () => {
    const id = await seed('Temporal', {
      description: 'Algo',
      suggestedType: 'SALES',
    });
    await ctx.prisma.agent.update({
      where: { id },
      data: { avatarVersion: 'abc' },
    });
    await mark(id).expect(204);
    await setStatus(id, 'DRAFT');

    const [item] = await list();
    expect(item).toEqual({
      id,
      name: 'Temporal',
      businessName: 'Tienda Natural',
      available: false,
      description: null,
      takesOrders: false,
      avatarVersion: null,
    });

    // Volver a marcarlo no falla (ya era favorito) …
    await mark(id).expect(204);
    // … y se puede quitar aunque no esté disponible.
    await unmark(id).expect(204);
    expect(await list()).toEqual([]);
  });

  it('CA-14: si se vuelve a publicar, se muestra normal', async () => {
    const id = await seed('Vuelve', { suggestedType: 'SALES' });
    await mark(id).expect(204);
    await setStatus(id, 'DRAFT');
    await setStatus(id, 'PUBLISHED');

    expect(await list()).toEqual([
      expect.objectContaining({ available: true, takesOrders: true }),
    ]);
  });

  it('no se puede marcar un Borrador ni un agente inexistente (404)', async () => {
    const draft = await seed('Oculto', { status: 'DRAFT' });
    await mark(draft).expect(404);
    await mark('00000000-0000-0000-0000-000000000000').expect(404);
    await mark('cualquier-cosa').expect(404);
    expect(await ctx.prisma.favorite.count()).toBe(0);
  });

  it('RN-5.4: si el agente se elimina, su favorito desaparece', async () => {
    const id = await seed('Se va');
    await mark(id).expect(204);
    await ctx.prisma.agent.delete({ where: { id } });
    expect(await list()).toEqual([]);
  });

  it('CA-16, CA-20: los favoritos son de la cuenta y cada consumidor solo ve los suyos', async () => {
    const id = await seed('Jabones');
    await mark(id).expect(204);

    // Otra sesión de la misma cuenta (otro dispositivo) los ve.
    const again = (
      await ctx
        .http()
        .post('/auth/login')
        .send({ email: validConsumer.email, password: validConsumer.password })
        .expect(200)
    ).body.accessToken as string;
    expect((await list(again)).map((f) => f.name)).toEqual(['Jabones']);

    // Otro consumidor no los ve, y quitar uno que no es suyo no afecta a nadie.
    const other = await tokenFor(ctx, otherConsumer);
    expect(await list(other)).toEqual([]);
    await unmark(id, other).expect(204);
    expect(await list()).toHaveLength(1);
  });

  it('CA-20: un admin recibe 403', async () => {
    const admin = (
      await ctx
        .http()
        .post('/auth/login')
        .send({ email: validAdmin.email, password: validAdmin.password })
        .expect(200)
    ).body.accessToken as string;
    await ctx
      .http()
      .get('/catalog/favorites')
      .set('Authorization', auth(admin))
      .expect(403);
    await mark('x', admin).expect(403);
  });
});
