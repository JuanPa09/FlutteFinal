import { AgentLimits } from '../src/agents/agent-limits.js';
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

const pdf = Buffer.from('%PDF-1.7\n1 0 obj << /Type /Catalog >> endobj\n%%EOF');
const csv = Buffer.from('nombre,precio\nJabón,12.50\n');
const exe = Buffer.from([0x4d, 0x5a, 0x90, 0x00, 0x03, 0x00, 0x00, 0x00]);

describe('Fuentes archivo (spec 002)', () => {
  let ctx: TestContext;
  let storage: FileStorage;
  let admin: string;
  let agentId: string;

  beforeAll(async () => {
    ctx = await createTestApp({
      customize: (builder) =>
        builder.overrideProvider(AgentLimits).useValue({
          maxAgentsPerAdmin: 20,
          maxSourcesPerAgent: 2,
          maxUploadBytes: 1024 * 1024, // 1 MB para probar CA-13 sin subir 20 MB
        }),
    });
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
        .send({ name: 'Tienda Natural' })
        .expect(201)
    ).body.id;
  });
  afterAll(() => ctx.app.close());

  const upload = (content: Buffer, name: string, token = admin, id = agentId) =>
    ctx
      .http()
      .post(`/agents/${id}/sources/files`)
      .set('Authorization', `Bearer ${token}`)
      .attach('file', content, name);

  const storedFiles = () =>
    ctx.prisma.source.findMany({
      where: { type: 'FILE' },
      select: { storageKey: true },
    });

  describe('subida (CA-11 a CA-14)', () => {
    it('sube un PDF y lo guarda como fuente pendiente', async () => {
      const res = await upload(pdf, 'catalogo.pdf').expect(201);
      expect(res.body).toMatchObject({
        type: 'FILE',
        status: 'PENDING',
        fileName: 'catalogo.pdf',
        sizeBytes: pdf.length,
        url: null,
      });
      expect(res.body.storageKey).toBeUndefined();
      expect(res.body.mimeType).toBeUndefined();

      const [{ storageKey }] = await storedFiles();
      expect((await storage.read(storageKey!)).equals(pdf)).toBe(true);
    });

    it('conserva nombres con tildes y eñes', async () => {
      const res = await upload(csv, 'Catálogo Jabón Niño.csv').expect(201);
      expect(res.body.fileName).toBe('Catálogo Jabón Niño.csv');
    });

    it('CA-12: formato no permitido → 415', async () => {
      const res = await upload(Buffer.from('x'), 'foto.jpg').expect(415);
      expect(res.body).toMatchObject({
        code: 'UNSUPPORTED_FILE_TYPE',
        message: 'Formato no permitido. Usa PDF, TXT, Markdown o CSV',
      });
    });

    it('CA-13: archivo demasiado grande → 413', async () => {
      const big = Buffer.alloc(1024 * 1024 + 10, 0x41);
      const res = await upload(big, 'grande.txt').expect(413);
      expect(res.body).toMatchObject({
        code: 'FILE_TOO_LARGE',
        message: 'El archivo supera el máximo de 1 MB',
      });
      expect(await storedFiles()).toHaveLength(0);
    });

    it('CA-14: un ejecutable renombrado a .pdf → 422', async () => {
      const res = await upload(exe, 'factura.pdf').expect(422);
      expect(res.body.code).toBe('FILE_CONTENT_MISMATCH');
      expect(await storedFiles()).toHaveLength(0);
    });

    it('archivo vacío → 422 EMPTY_FILE', async () => {
      const res = await upload(Buffer.alloc(0), 'vacio.txt').expect(422);
      expect(res.body).toMatchObject({
        code: 'EMPTY_FILE',
        message: 'El archivo está vacío',
      });
    });

    it('sin archivo → 400', async () => {
      const res = await ctx
        .http()
        .post(`/agents/${agentId}/sources/files`)
        .set('Authorization', `Bearer ${admin}`)
        .field('otro', 'x')
        .expect(400);
      expect(res.body.details.fields.file).toEqual(['Selecciona un archivo']);
    });

    it('CA-21: respeta el máximo de fuentes y no deja archivos sueltos', async () => {
      await upload(pdf, 'a.pdf').expect(201);
      await upload(csv, 'b.csv').expect(201);
      const res = await upload(pdf, 'c.pdf').expect(409);
      expect(res.body.code).toBe('SOURCE_LIMIT_REACHED');
      expect(await storedFiles()).toHaveLength(2);
    });

    it('CA-22: no permite subir al agente de otro admin', async () => {
      const other = await tokenFor(ctx, secondAdmin);
      await upload(pdf, 'a.pdf', other).expect(404);
      expect(await storedFiles()).toHaveLength(0);
    });

    it('un consumidor recibe 403', async () => {
      const consumer = await tokenFor(ctx, validConsumer);
      await upload(pdf, 'a.pdf', consumer).expect(403);
    });
  });

  describe('eliminar fuentes y agentes (CA-9, CA-20, RN-2.8)', () => {
    const remove = (sourceId: string, token = admin, id = agentId) =>
      ctx
        .http()
        .delete(`/agents/${id}/sources/${sourceId}`)
        .set('Authorization', `Bearer ${token}`);

    it('CA-20: quita la fuente y borra su archivo', async () => {
      const source = (await upload(pdf, 'a.pdf').expect(201)).body;
      const [{ storageKey }] = await storedFiles();

      await remove(source.id).expect(204);

      expect(await ctx.prisma.source.count()).toBe(0);
      await expect(storage.read(storageKey!)).rejects.toThrow();
    });

    it('CA-22: otro admin no puede quitar la fuente', async () => {
      const source = (await upload(pdf, 'a.pdf').expect(201)).body;
      const other = await tokenFor(ctx, secondAdmin);
      await remove(source.id, other).expect(404);
      expect(await ctx.prisma.source.count()).toBe(1);
    });

    it('la fuente debe pertenecer al agente indicado en la ruta', async () => {
      const source = (await upload(pdf, 'a.pdf').expect(201)).body;
      const otherAgent = (
        await ctx
          .http()
          .post('/agents')
          .set('Authorization', `Bearer ${admin}`)
          .send({ name: 'Otro agente' })
          .expect(201)
      ).body.id;
      await remove(source.id, admin, otherAgent).expect(404);
    });

    it('CA-9: eliminar el agente borra sus archivos del disco', async () => {
      await upload(pdf, 'a.pdf').expect(201);
      await upload(csv, 'b.csv').expect(201);
      const keys = (await storedFiles()).map((s) => s.storageKey!);

      await ctx
        .http()
        .delete(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(204);

      expect(await ctx.prisma.source.count()).toBe(0);
      for (const key of keys) await expect(storage.read(key)).rejects.toThrow();
    });
  });
});
