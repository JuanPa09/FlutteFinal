import { Injectable } from '@nestjs/common';
import { FileStorage } from '../../core/storage/file-storage.js';
import { ExtractedContent, ExtractionError } from './extraction.types.js';
import { PdfExtractor } from './pdf.extractor.js';
import { extractTextFile } from './text-file.extractor.js';
import { WebPageExtractor } from './web-page.extractor.js';

/** Lo mínimo de una fuente que hace falta para leerla. */
export interface SourceToExtract {
  id: string;
  type: 'FILE' | 'URL';
  url: string | null;
  storageKey: string | null;
  mimeType: string | null;
}

/** Elige el extractor según el tipo de fuente (plan 003 §6). */
@Injectable()
export class SourceExtractor {
  constructor(
    private readonly storage: FileStorage,
    private readonly pdf: PdfExtractor,
    private readonly web: WebPageExtractor,
  ) {}

  async extract(source: SourceToExtract): Promise<ExtractedContent> {
    if (source.type === 'URL') {
      if (!source.url)
        throw new ExtractionError('INTERNAL', 'Fuente URL sin dirección');
      return this.web.extract(source.url);
    }

    if (!source.storageKey)
      throw new ExtractionError('INTERNAL', 'Fuente sin archivo');
    let bytes: Uint8Array;
    try {
      bytes = await this.storage.read(source.storageKey);
    } catch (error) {
      throw new ExtractionError(
        'INTERNAL',
        `No se pudo leer el archivo: ${(error as Error).message}`,
      );
    }
    return source.mimeType === 'application/pdf'
      ? this.pdf.extract(bytes)
      : extractTextFile(bytes);
  }
}
