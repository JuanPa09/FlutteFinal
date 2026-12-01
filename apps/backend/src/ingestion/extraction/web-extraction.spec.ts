import { createServer, Server } from 'node:http';
import { AddressInfo } from 'node:net';
import { ConfigService } from '@nestjs/config';
import { PDFDocument, StandardFonts } from 'pdf-lib';
import { isPublicIp } from '../../core/security/ip-ranges.js';
import {
  DnsResolver,
  UrlSafetyPolicy,
} from '../../core/security/url-safety-policy.js';
import { ExtractionError, PdfTranscriber } from './extraction.types.js';
import { PdfExtractor } from './pdf.extractor.js';
import { FetchPolicy, SafeHttpClient } from './safe-http.client.js';
import { htmlToText, WebPageExtractor } from './web-page.extractor.js';

const paragraph =
  'Para configurar la facturación, abre Ajustes y elige la pestaña Facturación. Allí puedes ' +
  'cambiar el método de pago, descargar facturas anteriores y actualizar tus datos fiscales. ';

const articleHtml = `<!doctype html><html><head><title>Guía de facturación</title>
<script>window.evil = true</script></head><body>
<nav><a href="/">Inicio</a> <a href="/precios">Precios</a> <a href="/blog">Blog</a></nav>
<aside class="ads">¡Compra ahora! Publicidad</aside>
<article><h1>Guía de facturación</h1>
<p>${paragraph}</p><p>${paragraph}</p>
<ul><li>Paso uno: abrir Ajustes</li><li>Paso dos: Facturación</li></ul>
</article><footer>© 2026 Empresa</footer></body></html>`;

const jsOnlyHtml = `<!doctype html><html><head><title>App</title></head>
<body><div id="root"></div><script src="/app.js"></script></body></html>`;

async function pdfBytes(): Promise<Uint8Array> {
  const doc = await PDFDocument.create();
  const font = await doc.embedFont(StandardFonts.Helvetica);
  doc
    .addPage()
    .drawText('Manual del producto: instrucciones completas de uso seguro.', {
      x: 40,
      y: 700,
      size: 12,
      font,
    });
  return doc.save();
}

let server: Server;
let base: string;
let port: number;

beforeAll(async () => {
  const pdf = await pdfBytes();
  server = createServer((req, res) => {
    const send = (status: number, type: string, body: string | Uint8Array) => {
      res.writeHead(status, { 'content-type': type });
      res.end(body);
    };
    switch (req.url) {
      case '/article':
        return send(200, 'text/html; charset=utf-8', articleHtml);
      case '/latin1':
        return send(
          200,
          'text/plain; charset=iso-8859-1',
          Buffer.from(`Jab\xf3n ${'x'.repeat(250)}`, 'latin1'),
        );
      case '/js-only':
        return send(200, 'text/html', jsOnlyHtml);
      case '/text':
        return send(
          200,
          'text/plain',
          `Preguntas frecuentes.\n\n${paragraph.repeat(2)}`,
        );
      case '/pdf':
        return send(200, 'application/pdf', pdf);
      case '/image':
        return send(200, 'image/png', Buffer.from([0x89, 0x50, 0x4e, 0x47]));
      case '/missing':
        return send(404, 'text/html', 'no existe');
      case '/error':
        return send(500, 'text/html', 'falla');
      case '/redirect':
        res.writeHead(301, { location: '/article' });
        return res.end();
      case '/redirect-internal':
        res.writeHead(302, { location: 'http://127.0.0.1:1/admin' });
        return res.end();
      case '/loop':
        res.writeHead(302, { location: '/loop' });
        return res.end();
      case '/big':
        res.writeHead(200, { 'content-type': 'text/plain' });
        return res.end(Buffer.alloc(3 * 1024 * 1024, 0x61));
      case '/slow':
        setTimeout(() => send(200, 'text/plain', 'tarde'), 2000);
        return;
      default:
        return send(404, 'text/plain', '');
    }
  });
  await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  port = (server.address() as AddressInfo).port;
  base = `http://127.0.0.1:${port}`;
});

afterAll(() => new Promise((resolve) => server.close(resolve)));

const config = {
  get: (key: string) =>
    ({
      FETCH_TIMEOUT_MS: 1000,
      FETCH_MAX_BYTES: 1024 * 1024,
      MAX_PDF_PAGES: 100,
    })[key],
} as ConfigService;

class NoDns extends DnsResolver {
  resolveAll(): Promise<string[]> {
    return Promise.resolve([]);
  }
}
const realUrlPolicy = new UrlSafetyPolicy(new NoDns());

/** Solo para tests: permite el servidor local en su puerto, y nada más. */
const testServerOnly = (): FetchPolicy => ({
  isUrlAllowed: (url) => Promise.resolve(new URL(url).port === String(port)),
  isAddressAllowed: (ip) => ip === '127.0.0.1' || isPublicIp(ip),
});

const transcriber = new (class extends PdfTranscriber {
  transcribePdf(): Promise<string> {
    return Promise.resolve('');
  }
})();

function extractor(policy?: FetchPolicy) {
  const http = new SafeHttpClient(config, realUrlPolicy, policy);
  return new WebPageExtractor(http, new PdfExtractor(transcriber, config));
}

async function failure(promise: Promise<unknown>): Promise<string> {
  const error = await promise.then(
    () => null,
    (e: unknown) => e,
  );
  expect(error).toBeInstanceOf(ExtractionError);
  return (error as ExtractionError).code;
}

describe('WebPageExtractor (CA-5)', () => {
  const web = () => extractor(testServerOnly());

  it('extrae solo el contenido principal de un artículo', async () => {
    const { text } = await web().extract(`${base}/article`);
    expect(text).toContain('Guía de facturación');
    expect(text).toContain('cambiar el método de pago');
    expect(text).toContain('- Paso uno: abrir Ajustes');
    expect(text).not.toContain('Publicidad');
    expect(text).not.toContain('window.evil');
  });

  it('sigue redirecciones permitidas', async () => {
    const { text } = await web().extract(`${base}/redirect`);
    expect(text).toContain('Guía de facturación');
  });

  it('respeta el charset declarado', async () => {
    const { text } = await web().extract(`${base}/latin1`);
    expect(text.startsWith('Jabón')).toBe(true);
  });

  it('lee páginas de texto plano y PDFs servidos por URL', async () => {
    expect((await web().extract(`${base}/text`)).text).toContain(
      'Preguntas frecuentes',
    );
    const pdf = await web().extract(`${base}/pdf`);
    expect(pdf.text).toContain('Manual del producto');
    expect(pdf.pageCount).toBe(1);
  });

  it('una página que necesita JavaScript → NO_CONTENT', async () => {
    expect(await failure(web().extract(`${base}/js-only`))).toBe('NO_CONTENT');
  });

  it.each([
    ['/missing', 'NOT_FOUND'],
    ['/error', 'FETCH_FAILED'],
    ['/image', 'UNSUPPORTED_CONTENT'],
    ['/loop', 'FETCH_FAILED'],
    ['/big', 'FETCH_FAILED'],
    ['/slow', 'FETCH_FAILED'],
  ])('%s → %s', async (path, code) => {
    expect(await failure(web().extract(`${base}${path}`))).toBe(code);
  });

  it('un servidor que rechaza la conexión → FETCH_FAILED', async () => {
    const anyLocal: FetchPolicy = {
      isUrlAllowed: () => Promise.resolve(true),
      isAddressAllowed: () => true,
    };
    expect(
      await failure(extractor(anyLocal).extract('http://127.0.0.1:1/x')),
    ).toBe('FETCH_FAILED');
  });
});

describe('SafeHttpClient con la política real (CA-6, ADR-0005)', () => {
  it('rechaza localhost e IPs privadas antes de conectar', async () => {
    const web = extractor();
    expect(await failure(web.extract(`http://localhost:${port}/article`))).toBe(
      'URL_NOT_ALLOWED',
    );
    expect(await failure(web.extract(`${base}/article`))).toBe(
      'URL_NOT_ALLOWED',
    );
  });

  it('rechaza una redirección hacia la red interna', async () => {
    // El primer salto está permitido; el destino de la redirección (otro puerto interno) no.
    expect(
      await failure(
        extractor(testServerOnly()).extract(`${base}/redirect-internal`),
      ),
    ).toBe('URL_NOT_ALLOWED');
  });

  it('DNS rebinding: un nombre que pasa el chequeo pero resuelve a una IP privada al conectar', async () => {
    // La URL "pasa" (se simula un DNS que en el registro respondía una IP pública),
    // pero al conectar "localhost" resuelve a 127.0.0.1: se bloquea en el lookup.
    const rebinding: FetchPolicy = {
      isUrlAllowed: () => Promise.resolve(true),
      isAddressAllowed: isPublicIp,
    };
    expect(
      await failure(
        extractor(rebinding).extract(`http://localhost:${port}/article`),
      ),
    ).toBe('URL_NOT_ALLOWED');
  });
});

describe('htmlToText', () => {
  it('conserva párrafos y listas', () => {
    expect(
      htmlToText('<p>Uno</p><p>Dos</p><ul><li>a</li><li>b</li></ul>').trim(),
    ).toBe('Uno\nDos\n\n- a\n- b');
  });
});
