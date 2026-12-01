import sharp from 'sharp';
import { FileStorage } from '../src/core/storage/file-storage.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

const image = (
  format: 'jpeg' | 'png' | 'webp',
  background = { r: 30, g: 120, b: 60 },
) =>
  sharp({ create: { width: 300, height: 200, channels: 3, background } })
    .toFormat(format)
    .toBuffer();

describe('Imagen del agente (spec 004, ADR-0007)', () => {
  let ctx: TestContext;
  let storage: FileStorage;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
    storage = ctx.app.get(FileStorage);
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await ctx
        .http()
        .post('/agents')
        .set('Authorization', `Bearer ${admin}`)
        .send({ name: 'Tienda Sofía' })
        .expect(201)
    ).body.id;
  });
  afterAll(() => ctx.app.close());

  const upload = (
    bytes: Buffer,
    name = 'logo.jpg',
    token = admin,
    id = agentId,
  ) =>
    ctx
      .http()
      .put(`/agents/${id}/avatar`)
      .set('Authorization', `Bearer ${token}`)
      .attach('image', bytes, name);
  const fetchAvatar = (token = admin) =>
    ctx
      .http()
      .get(`/agents/${agentId}/avatar`)
      .set('Authorization', `Bearer ${token}`)
      .buffer(true)
      .parse((res, done) => {
        const chunks: Buffer[] = [];
        res.on('data', (chunk: Buffer) => chunks.push(chunk));
        res.on('end', () => done(null, Buffer.concat(chunks)));
      });
  const remove = (token = admin) =>
    ctx
      .http()
      .delete(`/agents/${agentId}/avatar`)
      .set('Authorization', `Bearer ${token}`);
  const agentRow = () =>
    ctx.prisma.agent.findUniqueOrThrow({ where: { id: agentId } });
  const detail = async () =>
    (
      await ctx
        .http()
        .get(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(200)
    ).body;

  describe('subir y ver (CA-8)', () => {
    it.each([
      ['jpeg', 'logo.jpg'],
      ['png', 'logo.png'],
      ['webp', 'logo.webp'],
    ] as const)(
      'acepta %s, la guarda como WebP de 512×512 y la expone en el detalle y la lista',
      async (format, name) => {
        const { body } = await upload(await image(format), name).expect(200);
        expect(body.avatarVersion).toMatch(/^[0-9a-f]{16}$/);

        expect((await detail()).avatarVersion).toBe(body.avatarVersion);
        const list = await ctx
          .http()
          .get('/agents')
          .set('Authorization', `Bearer ${admin}`)
          .expect(200);
        expect(list.body[0].avatarVersion).toBe(body.avatarVersion);

        const res = await fetchAvatar().expect(200);
        expect(res.headers['content-type']).toBe('image/webp');
        expect(res.headers.etag).toBe(`"${body.avatarVersion}"`);
        expect(res.headers['cache-control']).toBe('private, max-age=86400');
        const meta = await sharp(res.body as Buffer).metadata();
        expect([meta.format, meta.width, meta.height]).toEqual([
          'webp',
          512,
          512,
        ]);
      },
    );

    it('con la versión que ya tiene la app responde 304 sin la imagen', async () => {
      const { body } = await upload(await image('png')).expect(200);
      await ctx
        .http()
        .get(`/agents/${agentId}/avatar`)
        .set('Authorization', `Bearer ${admin}`)
        .set('If-None-Match', `"${body.avatarVersion}"`)
        .expect(304);
    });

    it('el formato se decide por el contenido: un PNG con nombre .jpg se acepta', async () => {
      await upload(await image('png'), 'logo.jpg').expect(200);
    });

    it('cambiar la imagen genera otra versión y borra la anterior', async () => {
      const first = (await upload(await image('png')).expect(200)).body;
      const firstKey = (await agentRow()).avatarKey!;
      const second = (
        await upload(await image('png', { r: 200, g: 10, b: 10 })).expect(200)
      ).body;

      expect(second.avatarVersion).not.toBe(first.avatarVersion);
      expect((await detail()).avatarVersion).toBe(second.avatarVersion);
      await expect(storage.read(firstKey)).rejects.toThrow();
      await expect(
        storage.read((await agentRow()).avatarKey!),
      ).resolves.toBeDefined();
    });

    it('sin imagen → 404 (la app muestra las iniciales, CA-10)', async () => {
      await fetchAvatar().expect(404);
      expect((await detail()).avatarVersion).toBeNull();
    });
  });

  describe('rechazos (CA-9)', () => {
    it('un PDF renombrado → 415', async () => {
      const { body } = await upload(
        Buffer.from('%PDF-1.7 contenido'),
        'logo.png',
      ).expect(415);
      expect(body).toMatchObject({
        code: 'UNSUPPORTED_IMAGE_TYPE',
        message: 'Formato no permitido. Usa JPG, PNG o WebP',
      });
    });

    it('un GIF → 415', async () => {
      await upload(
        await sharp({
          create: { width: 10, height: 10, channels: 3, background: 'red' },
        })
          .gif()
          .toBuffer(),
        'logo.gif',
      ).expect(415);
    });

    it('una imagen dañada → 422', async () => {
      const jpeg = await image('jpeg');
      const { body } = await upload(jpeg.subarray(0, 300)).expect(422);
      expect(body).toMatchObject({
        code: 'IMAGE_UNREADABLE',
        message: 'No pudimos leer esta imagen',
      });
    });

    it('más de 5 MB → 413, aunque el formato sea válido', async () => {
      const big = Buffer.concat([
        await image('jpeg'),
        Buffer.alloc(5 * 1024 * 1024),
      ]);
      const { body } = await upload(big).expect(413);
      expect(body).toMatchObject({
        code: 'IMAGE_TOO_LARGE',
        message: 'La imagen supera el máximo de 5 MB',
        details: { maxMb: 5 },
      });
    });

    it('más que el límite general de subida (20 MB) → el mismo 413', async () => {
      const { body } = await upload(Buffer.alloc(21 * 1024 * 1024)).expect(413);
      expect(body.code).toBe('IMAGE_TOO_LARGE');
    });

    it('sin archivo → 400', async () => {
      const { body } = await ctx
        .http()
        .put(`/agents/${agentId}/avatar`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(400);
      expect(body.details.fields.image).toEqual(['Selecciona una imagen']);
    });

    it('un rechazo no cambia la imagen anterior', async () => {
      const { body } = await upload(await image('png')).expect(200);
      await upload(Buffer.from('%PDF-1.7'), 'x.png').expect(415);
      expect((await detail()).avatarVersion).toBe(body.avatarVersion);
    });
  });

  describe('quitar (CA-10)', () => {
    it('vuelve a las iniciales, borra el archivo y es idempotente', async () => {
      await upload(await image('png')).expect(200);
      const key = (await agentRow()).avatarKey!;

      await remove().expect(204);
      expect((await detail()).avatarVersion).toBeNull();
      await fetchAvatar().expect(404);
      await expect(storage.read(key)).rejects.toThrow();

      await remove().expect(204);
    });

    it('eliminar el agente borra también su imagen', async () => {
      await upload(await image('png')).expect(200);
      const key = (await agentRow()).avatarKey!;
      await ctx
        .http()
        .delete(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(204);
      await expect(storage.read(key)).rejects.toThrow();
    });
  });

  describe('privacidad (CA-21)', () => {
    it('otro admin recibe 404 al subir, ver o quitar, sin cambiar nada', async () => {
      const { body } = await upload(await image('png')).expect(200);
      const other = await tokenFor(ctx, secondAdmin);

      await upload(await image('jpeg'), 'x.jpg', other).expect(404);
      await fetchAvatar(other).expect(404);
      await remove(other).expect(404);
      expect((await detail()).avatarVersion).toBe(body.avatarVersion);
    });

    it('un consumidor no puede subir ni quitar la imagen (403)', async () => {
      const consumer = await tokenFor(ctx, validConsumer);
      await upload(await image('png'), 'x.png', consumer).expect(403);
      await remove(consumer).expect(403);
    });
  });

  describe('consumidores (spec 005, RN-5.5)', () => {
    const setStatus = (status: 'DRAFT' | 'PUBLISHED') =>
      ctx.prisma.agent.update({ where: { id: agentId }, data: { status } });

    it('ven la imagen de un agente Publicado, con el mismo ETag', async () => {
      const { body } = await upload(await image('png')).expect(200);
      await setStatus('PUBLISHED');
      const consumer = await tokenFor(ctx, validConsumer);

      const res = await fetchAvatar(consumer).expect(200);
      expect(res.headers['content-type']).toBe('image/webp');
      expect(res.headers.etag).toBe(`"${body.avatarVersion}"`);
      expect((await sharp(res.body as Buffer).metadata()).width).toBe(512);
    });

    it('la de un Borrador → 404, como si no existiera', async () => {
      await upload(await image('png')).expect(200);
      const consumer = await tokenFor(ctx, validConsumer);
      await fetchAvatar(consumer).expect(404);

      await setStatus('PUBLISHED');
      await fetchAvatar(consumer).expect(200);
      await setStatus('DRAFT'); // al despublicarse deja de verse
      await fetchAvatar(consumer).expect(404);
    });

    it('un Publicado sin imagen → 404 (la app muestra las iniciales)', async () => {
      await setStatus('PUBLISHED');
      const consumer = await tokenFor(ctx, validConsumer);
      await fetchAvatar(consumer).expect(404);
    });

    it('el admin sigue viendo la de sus agentes en Borrador (004)', async () => {
      await upload(await image('png')).expect(200);
      await fetchAvatar().expect(200);
    });
  });
});
