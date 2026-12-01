import { Readability } from '@mozilla/readability';
import { Injectable } from '@nestjs/common';
import { parseHTML } from 'linkedom';
import {
  ExtractedContent,
  ExtractionError,
  normalizeText,
} from './extraction.types.js';
import { PdfExtractor } from './pdf.extractor.js';
import { FetchedResource, SafeHttpClient } from './safe-http.client.js';
import { decodeText } from './text-file.extractor.js';

/** Menos texto que esto en una página = no hay contenido útil (p. ej. páginas que requieren JS). */
export const MIN_PAGE_CHARS = 200;

const TEXT_TYPES = new Set([
  'text/plain',
  'text/markdown',
  'text/csv',
  'text/x-markdown',
]);
const HTML_TYPES = new Set(['text/html', 'application/xhtml+xml']);

/**
 * CA-5: descarga SOLO esa página y se queda con su contenido principal.
 * linkedom construye el DOM sin ejecutar scripts; Readability descarta menús y publicidad.
 */
@Injectable()
export class WebPageExtractor {
  constructor(
    private readonly http: SafeHttpClient,
    private readonly pdf: PdfExtractor,
  ) {}

  async extract(url: string): Promise<ExtractedContent> {
    const resource = await this.http.fetch(url);
    if (HTML_TYPES.has(resource.contentType)) return this.fromHtml(resource);
    if (TEXT_TYPES.has(resource.contentType)) {
      return this.ensureContent({ text: normalizeText(decode(resource)) });
    }
    if (resource.contentType === 'application/pdf')
      return this.pdf.extract(resource.body);
    throw new ExtractionError(
      'UNSUPPORTED_CONTENT',
      resource.contentType || 'sin tipo',
    );
  }

  private fromHtml(resource: FetchedResource): ExtractedContent {
    const { document } = parseHTML(decode(resource));
    const article = new Readability(document as unknown as Document).parse();
    if (!article?.content) throw new ExtractionError('NO_CONTENT');

    const text = normalizeText(
      [article.title?.trim(), htmlToText(article.content)]
        .filter(Boolean)
        .join('\n\n'),
    );
    return this.ensureContent({ text });
  }

  private ensureContent(content: ExtractedContent): ExtractedContent {
    if (content.text.length < MIN_PAGE_CHARS)
      throw new ExtractionError('NO_CONTENT');
    return content;
  }
}

/** Respeta el charset declarado; si no hay, detecta UTF-8 / Windows-1252. */
function decode(resource: FetchedResource): string {
  if (resource.charset) {
    try {
      return new TextDecoder(resource.charset).decode(resource.body);
    } catch {
      // charset desconocido → detección automática
    }
  }
  return decodeText(resource.body);
}

/** Convierte el HTML limpio de Readability a texto, conservando párrafos y listas. */
export function htmlToText(html: string): string {
  const withBreaks = html
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<li[^>]*>/gi, '\n- ')
    .replace(
      /<\/(p|div|h[1-6]|tr|pre|blockquote|table|ul|ol|section|article)>/gi,
      '$&\n',
    );
  const { document } = parseHTML(
    `<!doctype html><html><body>${withBreaks}</body></html>`,
  );
  return document.body.textContent ?? '';
}
