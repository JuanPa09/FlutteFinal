import { ConfigService } from '@nestjs/config';
import { PDFDocument, rgb, StandardFonts } from 'pdf-lib';
import { ExtractionError, PdfTranscriber } from './extraction.types.js';
import { PdfExtractor } from './pdf.extractor.js';

async function textPdf(pages: string[][]): Promise<Uint8Array> {
  const doc = await PDFDocument.create();
  const font = await doc.embedFont(StandardFonts.Helvetica);
  for (const lines of pages) {
    const page = doc.addPage([595, 842]);
    lines.forEach((line, i) =>
      page.drawText(line, { x: 50, y: 780 - i * 20, size: 12, font }),
    );
  }
  return doc.save();
}

/** Simula un escaneo: páginas con un rectángulo (imagen) y sin texto. */
async function scannedPdf(pages: number): Promise<Uint8Array> {
  const doc = await PDFDocument.create();
  for (let i = 0; i < pages; i++) {
    doc.addPage([595, 842]).drawRectangle({
      x: 50,
      y: 50,
      width: 400,
      height: 600,
      color: rgb(0.9, 0.9, 0.9),
    });
  }
  return doc.save();
}

class FakeTranscriber extends PdfTranscriber {
  calls = 0;
  constructor(
    private readonly result: string | Error = 'Texto transcrito del escaneo',
  ) {
    super();
  }
  transcribePdf(): Promise<string> {
    this.calls++;
    return this.result instanceof Error
      ? Promise.reject(this.result)
      : Promise.resolve(this.result);
  }
}

const config = (maxPages = 100) =>
  ({
    get: (key: string) => (key === 'MAX_PDF_PAGES' ? maxPages : undefined),
  }) as ConfigService;

const expectCode = async (promise: Promise<unknown>, code: string) => {
  const error = await promise.then(
    () => null,
    (e: unknown) => e,
  );
  expect(error).toBeInstanceOf(ExtractionError);
  expect((error as ExtractionError).code).toBe(code);
};

describe('PdfExtractor (CA-3, RN-3.7)', () => {
  it('extrae el texto de un PDF con texto, sin llamar a la IA', async () => {
    const transcriber = new FakeTranscriber();
    const extractor = new PdfExtractor(transcriber, config());
    const pdf = await textPdf([
      [
        'Catálogo Tienda Natural 2026',
        'Jabón de avena - Q25.00',
        'Champú de romero - Q48.50',
      ],
      ['Precauciones: uso externo. Mantener fuera del alcance de niños.'],
    ]);

    const result = await extractor.extract(pdf);

    expect(result.pageCount).toBe(2);
    expect(result.text).toContain('Jabón de avena - Q25.00');
    expect(result.text).toContain('Mantener fuera del alcance de niños');
    expect(transcriber.calls).toBe(0);
  });

  it('un PDF escaneado (sin texto) se transcribe con la IA', async () => {
    const transcriber = new FakeTranscriber('Jabón de avena Q25');
    const result = await new PdfExtractor(transcriber, config()).extract(
      await scannedPdf(2),
    );
    expect(transcriber.calls).toBe(1);
    expect(result).toEqual({ text: 'Jabón de avena Q25', pageCount: 2 });
  });

  it('si la transcripción falla → TRANSCRIPTION_FAILED', async () => {
    const extractor = new PdfExtractor(
      new FakeTranscriber(new Error('sin red')),
      config(),
    );
    await expectCode(
      extractor.extract(await scannedPdf(1)),
      'TRANSCRIPTION_FAILED',
    );
  });

  it('una transcripción vacía → NO_CONTENT', async () => {
    const extractor = new PdfExtractor(new FakeTranscriber('   '), config());
    await expectCode(extractor.extract(await scannedPdf(1)), 'NO_CONTENT');
  });

  it('RN-3.7: más páginas que el máximo → PDF_TOO_MANY_PAGES, sin transcribir', async () => {
    const transcriber = new FakeTranscriber();
    const extractor = new PdfExtractor(transcriber, config(3));
    await expectCode(
      extractor.extract(await scannedPdf(4)),
      'PDF_TOO_MANY_PAGES',
    );
    expect(transcriber.calls).toBe(0);
  });

  it('un PDF dañado → PDF_UNREADABLE', async () => {
    const extractor = new PdfExtractor(new FakeTranscriber(), config());
    await expectCode(
      extractor.extract(
        new TextEncoder().encode('%PDF-1.7\nesto no es un pdf real'),
      ),
      'PDF_UNREADABLE',
    );
  });
});
