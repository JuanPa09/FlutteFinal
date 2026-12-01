import { createServer, Server } from 'node:http';
import { AddressInfo } from 'node:net';
import { PDFDocument, StandardFonts } from 'pdf-lib';
import {
  FETCH_POLICY,
  FetchPolicy,
} from '../src/ingestion/extraction/safe-http.client.js';
import { SourceExtractor } from '../src/ingestion/extraction/source-extractor.js';
import { IngestionSettings } from '../src/ingestion/ingestion.settings.js';
import { IngestionWorker } from '../src/ingestion/ingestion.worker.js';
import { DnsResolver } from '../src/core/security/url-safety-policy.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
} from './helpers.js';

const longText =
  'Nuestra tienda ofrece productos naturales hechos a mano. '.repeat(10);

let server: Server;
let port: number;

/** Solo para tests: el worker puede descargar del servidor local; el resto sigue la política real. */
const localServerPolicy = (): FetchPolicy => ({
  isUrlAllowed: (url) => Promise.resolve(new URL(url).port === String(port)),
  isAddressAllowed: () => true,
});

/** La URL se registra con un dominio público ficticio (la API rechaza 127.0.0.1) y se reescribe al descargar. */
class PublicDns extends DnsResolver {
  resolveAll(): Promise<string[]> {
    return Promise.resolve(['93.184.216.34']);
  }
}

beforeAll(async () => {
  server = createServer((req, res) => {
    if (req.url === '/faq') {
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
      return res.end(
        `<html><body><article><h1>Preguntas frecuentes</h1><p>${longText}</p></article></body></html>`,
      );
    }
    res.writeHead(404);
    res.end();
  });
  await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  port = (server.address() as AddressInfo).port;
});
afterAll(() => new Promise((resolve) => server.close(resolve)));

async function pdf(text: string): Promise<Buffer> {
  const doc = await PDFDocument.create();
  const font = await doc.embedFont(StandardFonts.Helvetica);
  doc.addPage().drawText(text, { x: 40, y: 700, size: 11, font });
  return Buffer.from(await doc.save());
}

describe('Ingesta: procesamiento de fuentes (spec 003)', () => {
  let ctx: TestContext;
  let worker: IngestionWorker;
  let admin: string;
  let agentId: string;

  async function setup(settings: Partial<IngestionSettings> = {}) {
    ctx = await createTestApp({
      customize: (builder) =>
        builder
          .overrideProvider(FETCH_POLICY)
          .useValue(localServerPolicy())
          .overrideProvider(DnsResolver)
          .useValue(new PublicDns())
          .overrideProvider(IngestionSettings)
          .useValue({
            workerEnabled: false,
            pollMs: 1000,
            concurrency: 2,
            analysisDebounceMs: 0,
            maxKnowledgeChars: 1_500_000,
            sourceLeaseMs: 5 * 60_000,
            analysisLeaseMs: 10 * 60_000,
            analysisBackoffMs: [0, 0, 0],
            ...settings,
          }),
    });
    worker = ctx.app.get(IngestionWorker);
  }

  async function freshAgent() {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    agentId = (
      await ctx
        .http()
        .post('/agents')
        .set('Authorization', `Bearer ${admin}`)
        .send({ name: 'Tienda' })
        .expect(201)
    ).body.id;
  }

  const upload = (content: Buffer, name: string) =>
    ctx
      .http()
      .post(`/agents/${agentId}/sources/files`)
      .set('Authorization', `Bearer ${admin}`)
      .attach('file', content, name)
      .expect(201);

  const addUrl = (url: string) =>
    ctx
      .http()
      .post(`/agents/${agentId}/sources/urls`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ url })
      .expect(201);

  /** Registra la URL con un dominio "público" y la reescribe al servidor local, como haría el DNS. */
  async function addLocalPage(path: string) {
    const res = await addUrl(`https://docs.tienda-natural.com${path}`);
    await ctx.prisma.source.update({
      where: { id: res.body.id },
      data: { url: `http://127.0.0.1:${port}${path}` },
    });
    return res.body.id as string;
  }

  const sourceRow = (id: string) =>
    ctx.prisma.source.findUniqueOrThrow({ where: { id } });

  describe('con límites normales', () => {
    beforeAll(() => setup());
    beforeEach(() => freshAgent());
    afterAll(() => ctx.app.close());

    it('CA-1: una fuente nueva queda Pendiente y el worker la deja Lista', async () => {
      const { body } = await upload(
        Buffer.from(`Catálogo\n${longText}`),
        'catalogo.txt',
      );
      expect(body.status).toBe('PENDING');

      expect(await worker.runOnce()).toBe(true);

      const row = await sourceRow(body.id);
      expect(row.status).toBe('READY');
      expect(row.extractedText).toContain('Catálogo');
      expect(row.extractedChars).toBe(row.extractedText!.length);
      expect(row.attempts).toBe(1);
      expect(row.lockedUntil).toBeNull();
      // El siguiente trabajo es el análisis que pidió la fuente (T7); después no queda nada.
      expect(await worker.runOnce()).toBe(true);
      expect(await worker.runOnce()).toBe(false);
    });

    it('CA-2: el estado se ve en el detalle del agente', async () => {
      await upload(Buffer.from(longText), 'a.txt');
      await worker.runOnce();
      const res = await ctx
        .http()
        .get(`/agents/${agentId}`)
        .set('Authorization', `Bearer ${admin}`)
        .expect(200);
      expect(res.body.sources[0].status).toBe('READY');
    });

    it('CA-4: un CSV en la codificación de Excel se lee con tildes', async () => {
      const latin1 = Buffer.from(
        `nombre,precio\nJab\xf3n de avena,25\n${longText}`,
        'latin1',
      );
      const { body } = await upload(latin1, 'productos.csv');
      await worker.runOnce();
      expect((await sourceRow(body.id)).extractedText).toContain(
        'Jabón de avena,25',
      );
    });

    it('CA-3: un PDF con texto se lee y guarda su número de páginas', async () => {
      const { body } = await upload(
        await pdf(
          'Manual de uso del champu de romero: aplicar sobre el cabello humedo y enjuagar.',
        ),
        'manual.pdf',
      );
      await worker.runOnce();
      const row = await sourceRow(body.id);
      expect(row.status).toBe('READY');
      expect(row.extractedText).toContain('Manual de uso');
      expect(row.pageCount).toBe(1);
    });

    it('CA-5: una página web se descarga y se limpia', async () => {
      const id = await addLocalPage('/faq');
      await worker.runOnce();
      const row = await sourceRow(id);
      expect(row.status).toBe('READY');
      expect(row.extractedText).toContain('Preguntas frecuentes');
    });

    it('CA-7: una página inexistente queda Con error y con su motivo', async () => {
      const id = await addLocalPage('/no-existe');
      await worker.runOnce();
      const row = await sourceRow(id);
      expect(row.status).toBe('FAILED');
      expect(row.failureCode).toBe('NOT_FOUND');
      expect(row.extractedText).toBeNull();
    });

    it('al terminar una fuente se pide un análisis del agente (CA-16)', async () => {
      await upload(Buffer.from(longText), 'a.txt');
      await worker.runOnce();
      const agent = await ctx.prisma.agent.findUniqueOrThrow({
        where: { id: agentId },
      });
      expect(agent.analysisStatus).toBe('PENDING');
      expect(agent.analysisRequestedAt).not.toBeNull();
    });

    it('ADR-0006: retoma una fuente cuyo arrendamiento venció, no una vigente', async () => {
      const { body } = await upload(Buffer.from(longText), 'a.txt');
      await ctx.prisma.source.update({
        where: { id: body.id },
        data: {
          status: 'PROCESSING',
          lockedUntil: new Date(Date.now() + 60_000),
        },
      });
      expect(await worker.runOnce()).toBe(false);

      await ctx.prisma.source.update({
        where: { id: body.id },
        data: { lockedUntil: new Date(Date.now() - 1000) },
      });
      expect(await worker.runOnce()).toBe(true);
      expect((await sourceRow(body.id)).status).toBe('READY');
    });

    it('ADR-0006: dos procesos en paralelo nunca toman la misma fuente', async () => {
      const ids = [];
      for (const name of ['a.txt', 'b.txt', 'c.txt'])
        ids.push((await upload(Buffer.from(longText), name)).body.id);

      await Promise.all([
        worker.runUntilIdle(),
        worker.runUntilIdle(),
        worker.runUntilIdle(),
      ]);

      for (const id of ids) {
        const row = await sourceRow(id);
        expect(row.status).toBe('READY');
        expect(row.attempts).toBe(1);
      }
    });

    it('caso borde: si la fuente se borra mientras se procesa, no pasa nada', async () => {
      await upload(Buffer.from(longText), 'a.txt');
      const extractor = ctx.app.get(SourceExtractor);
      const original = extractor.extract.bind(extractor);
      const spy = vi
        .spyOn(extractor, 'extract')
        .mockImplementation(async (source) => {
          await ctx.prisma.source.delete({ where: { id: source.id } });
          return original(source).catch(() => ({ text: longText }));
        });

      await expect(worker.runOnce()).resolves.toBe(true);
      expect(await ctx.prisma.source.count()).toBe(0);
      spy.mockRestore();
    });
  });

  describe('CA-8: límite total de conocimiento', () => {
    beforeAll(() => setup({ maxKnowledgeChars: 1000 }));
    beforeEach(() => freshAgent());
    afterAll(() => ctx.app.close());

    it('la fuente que supera el máximo queda Con error y las anteriores siguen Listas', async () => {
      const first = (await upload(Buffer.from('a'.repeat(700)), 'a.txt')).body
        .id;
      const second = (await upload(Buffer.from('b'.repeat(700)), 'b.txt')).body
        .id;

      await worker.runUntilIdle();

      expect((await sourceRow(first)).status).toBe('READY');
      const row = await sourceRow(second);
      expect(row.status).toBe('FAILED');
      expect(row.failureCode).toBe('KNOWLEDGE_LIMIT');
    });
  });
});
