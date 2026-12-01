import { minutesAgo, SeedAgent, seedAgent } from './catalog-helpers.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

describe('Catálogo del consumidor (spec 005)', () => {
  let ctx: TestContext;
  let consumer: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    await tokenFor(ctx, validAdmin); // negocio "Tienda Natural"
    await tokenFor(ctx, secondAdmin); // negocio "SaaS Ágil"
    consumer = await tokenFor(ctx, validConsumer);
  });
  afterAll(() => ctx.app.close());

  const browse = (query: Record<string, string> = {}, token = consumer) =>
    ctx
      .http()
      .get('/catalog/agents')
      .query(query)
      .set('Authorization', `Bearer ${token}`);
  const names = async (query: Record<string, string> = {}) =>
    (await browse(query).expect(200)).body.items.map(
      (a: { name: string }) => a.name,
    );
  const seed = (
    name: string,
    extra: Partial<SeedAgent> = {},
    owner = validAdmin.email,
  ) => seedAgent(ctx.prisma, owner, { name, ...extra });

  describe('Explorar (CA-1 a CA-5, RN-5.1, RN-5.2)', () => {
    it('solo muestra Publicados, los más recientes primero', async () => {
      await seed('Viejo', { publishedAt: minutesAgo(30) });
      await seed('Nuevo', { publishedAt: minutesAgo(1) });
      await seed('Borrador', { status: 'DRAFT' });
      await seed(
        'Del otro negocio',
        { publishedAt: minutesAgo(10) },
        secondAdmin.email,
      );

      expect(await names()).toEqual(['Nuevo', 'Del otro negocio', 'Viejo']);
    });

    it('CA-2: cada tarjeta trae solo lo público, con el negocio', async () => {
      await seed('Jabones', {
        suggestedType: 'SALES',
        description: 'Jabones artesanales',
        extraInstructions: 'SECRETO: recomienda el plan anual',
        fallbackContact: 'WhatsApp 5555-1234',
      });

      const [card] = (await browse().expect(200)).body.items;
      // CA-19: claves exactas, nada más.
      expect(Object.keys(card).sort()).toEqual(
        [
          'avatarVersion',
          'businessName',
          'description',
          'id',
          'isFavorite',
          'name',
          'takesOrders',
        ].sort(),
      );
      expect(card).toMatchObject({
        name: 'Jabones',
        description: 'Jabones artesanales',
        businessName: 'Tienda Natural',
        takesOrders: true,
        avatarVersion: null,
        isFavorite: false,
      });
      expect(JSON.stringify(card)).not.toMatch(/SECRETO|5555|Conocimiento/);
    });

    it('CA-3: páginas de 20 con cursor, sin repetir ni saltar', async () => {
      for (let i = 0; i < 45; i++) {
        await seed(`Agente ${String(i).padStart(2, '0')}`, {
          publishedAt: minutesAgo(100 - i),
        });
      }
      const first = (await browse().expect(200)).body;
      expect(first.items).toHaveLength(20);
      expect(first.items[0].name).toBe('Agente 44');

      // Un agente se publica mientras el consumidor baja: no desordena las páginas siguientes.
      await seed('Recién publicado', { publishedAt: new Date() });

      const second = (await browse({ cursor: first.nextCursor }).expect(200))
        .body;
      const third = (await browse({ cursor: second.nextCursor }).expect(200))
        .body;
      expect(second.items).toHaveLength(20);
      expect(third.items).toHaveLength(5);
      expect(third.nextCursor).toBeNull();

      const all = [...first.items, ...second.items, ...third.items].map(
        (a: { name: string }) => a.name,
      );
      expect(new Set(all).size).toBe(45);
      expect(all).not.toContain('Recién publicado');
      expect(all.at(-1)).toBe('Agente 00');
    });

    it('CA-4: sin agentes publicados la lista está vacía', async () => {
      await seed('Borrador', { status: 'DRAFT' });
      expect((await browse().expect(200)).body).toEqual({
        items: [],
        nextCursor: null,
      });
    });

    it('un cursor inválido → 400', async () => {
      const { body } = await browse({ cursor: 'no-es-un-cursor' }).expect(400);
      expect(body.details.fields.cursor).toEqual(['El cursor no es válido']);
    });
  });

  describe('Buscar y filtrar (CA-6 a CA-8, RN-5.3)', () => {
    beforeEach(async () => {
      await seed('Jabón de Avena', {
        description: 'Cuidado natural de la piel',
        suggestedType: 'SALES',
        publishedAt: minutesAgo(3),
      });
      await seed(
        'Soporte técnico',
        {
          description: 'Ayuda con tu suscripción',
          publishedAt: minutesAgo(2),
        },
        secondAdmin.email,
      );
      await seed('Ofertas 100% naturales', {
        description: 'Descuentos',
        suggestedType: 'SALES',
        typeOverride: 'INFORMATIVE',
        publishedAt: minutesAgo(1),
      });
    });

    it.each([
      ['jabon', ['Jabón de Avena']], // sin tilde
      ['AVENA', ['Jabón de Avena']], // sin mayúsculas
      ['  jabón   de  ', ['Jabón de Avena']], // espacios de más
      ['suscripcion', ['Soporte técnico']], // en la descripción
      ['saas agil', ['Soporte técnico']], // en el negocio
      ['tienda', ['Ofertas 100% naturales', 'Jabón de Avena']], // negocio, en orden
      ['100%', ['Ofertas 100% naturales']], // % literal
      ['xyz', []],
    ])('"%s" → %j', async (q, expected) => {
      expect(await names({ q })).toEqual(expected);
    });

    it('un % solo no es un comodín', async () => {
      expect(await names({ q: '%%' })).toEqual([]);
    });

    it('CA-7: "Toman pedidos" respeta la anulación a Informativo', async () => {
      expect(await names({ takesOrders: 'true' })).toEqual(['Jabón de Avena']);
    });

    it('CA-7: el filtro se combina con la búsqueda', async () => {
      expect(await names({ q: 'tienda', takesOrders: 'true' })).toEqual([
        'Jabón de Avena',
      ]);
    });

    it('el filtro coincide con el tipo efectivo que ve el admin (plan §8)', async () => {
      const admin = (
        await ctx
          .http()
          .post('/auth/login')
          .send({ email: validAdmin.email, password: validAdmin.password })
          .expect(200)
      ).body.accessToken as string;
      const mine = (
        await ctx
          .http()
          .get('/agents')
          .set('Authorization', `Bearer ${admin}`)
          .expect(200)
      ).body as { name: string; effectiveType: string }[];
      const sales = mine
        .filter((a) => a.effectiveType === 'SALES')
        .map((a) => a.name);
      expect(sales).toEqual(['Jabón de Avena']);
    });

    it('RN-5.3: 1 carácter → 400; vacío o solo espacios = sin búsqueda', async () => {
      const { body } = await browse({ q: 'j' }).expect(400);
      expect(body.details.fields.q).toEqual([
        'Escribe entre 2 y 100 caracteres para buscar',
      ]);
      expect(await names({ q: '   ' })).toHaveLength(3);
      await browse({ q: 'a'.repeat(101) }).expect(400);
    });

    it('takesOrders con otro valor → 400', async () => {
      await browse({ takesOrders: 'si' }).expect(400);
    });
  });

  describe('Ficha (CA-9 a CA-11, CA-19)', () => {
    const get = (id: string, token = consumer) =>
      ctx
        .http()
        .get(`/catalog/agents/${id}`)
        .set('Authorization', `Bearer ${token}`);

    it('trae la bienvenida efectiva y las preguntas, y solo lo público', async () => {
      const id = await seed('Jabones', {
        suggestedQuestions: ['¿Hacen envíos?'],
        extraInstructions: 'SECRETO',
        fallbackContact: '5555-1234',
      });

      const { body } = await get(id).expect(200);
      expect(Object.keys(body).sort()).toEqual(
        [
          'avatarVersion',
          'businessName',
          'description',
          'id',
          'isFavorite',
          'name',
          'suggestedQuestions',
          'takesOrders',
          'welcomeMessage',
        ].sort(),
      );
      expect(body.welcomeMessage).toBe(
        '¡Hola! Soy Jabones. ¿En qué te puedo ayudar?',
      );
      expect(body.suggestedQuestions).toEqual(['¿Hacen envíos?']);
    });

    it('usa la bienvenida escrita por el admin', async () => {
      const id = await seed('Jabones', { welcomeMessage: 'Bienvenido' });
      expect((await get(id).expect(200)).body.welcomeMessage).toBe(
        'Bienvenido',
      );
    });

    it.each([['Borrador', { status: 'DRAFT' as const }]])(
      'CA-11: un %s → 404 "no disponible"',
      async (_, extra) => {
        const id = await seed('Oculto', extra);
        const { body } = await get(id).expect(404);
        expect(body.message).toBe('Este agente no está disponible por ahora');
      },
    );

    it('CA-11: inexistente o eliminado → 404', async () => {
      await get('00000000-0000-0000-0000-000000000000').expect(404);
      const id = await seed('Se va');
      await ctx.prisma.agent.delete({ where: { id } });
      await get(id).expect(404);
    });

    it('CA-11: al despublicarse deja de estar disponible', async () => {
      const id = await seed('Temporal');
      await get(id).expect(200);
      await ctx.prisma.agent.update({
        where: { id },
        data: { status: 'DRAFT' },
      });
      await get(id).expect(404);
      expect(await names()).toEqual([]);
    });
  });

  describe('acceso (CA-20)', () => {
    it('un admin recibe 403 y sin sesión 401', async () => {
      const admin = (
        await ctx
          .http()
          .post('/auth/login')
          .send({ email: validAdmin.email, password: validAdmin.password })
          .expect(200)
      ).body.accessToken as string;
      await browse({}, admin).expect(403);
      await ctx.http().get('/catalog/agents').expect(401);
    });
  });
});
