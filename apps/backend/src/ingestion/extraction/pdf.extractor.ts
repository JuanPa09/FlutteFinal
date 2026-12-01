import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { extractText, getDocumentProxy } from 'unpdf';
import {
  ExtractedContent,
  ExtractionError,
  normalizeText,
  PdfTranscriber,
} from './extraction.types.js';

/** Por debajo de este promedio de caracteres por página se considera un escaneo (plan 003 §6.2). */
export const SCANNED_CHARS_PER_PAGE = 40;

/**
 * CA-3: PDF con texto → se extrae localmente; escaneado → transcripción con Claude.
 * RN-3.7: máximo de páginas por PDF.
 */
@Injectable()
export class PdfExtractor {
  private readonly maxPages: number;

  constructor(
    private readonly transcriber: PdfTranscriber,
    config: ConfigService,
  ) {
    this.maxPages = config.get<number>('MAX_PDF_PAGES') ?? 100;
  }

  async extract(bytes: Uint8Array): Promise<ExtractedContent> {
    let pages: string[];
    let pageCount: number;
    let pdf: Awaited<ReturnType<typeof getDocumentProxy>>;
    try {
      // pdf.js toma posesión del buffer: se le pasa una copia.
      pdf = await getDocumentProxy(new Uint8Array(bytes));
    } catch (error) {
      // PDF dañado o protegido con contraseña (PasswordException / InvalidPDFException).
      throw new ExtractionError('PDF_UNREADABLE', (error as Error).message);
    }
    try {
      pageCount = pdf.numPages;
      if (pageCount > this.maxPages) {
        throw new ExtractionError('PDF_TOO_MANY_PAGES', `${pageCount} páginas`);
      }
      ({ text: pages } = await extractText(pdf, { mergePages: false }));
    } catch (error) {
      if (error instanceof ExtractionError) throw error;
      throw new ExtractionError('PDF_UNREADABLE', (error as Error).message);
    } finally {
      await pdf.cleanup().catch(() => undefined);
    }

    const text = normalizeText(pages.join('\n\n'));
    if (text.length / Math.max(pageCount, 1) >= SCANNED_CHARS_PER_PAGE) {
      return { text, pageCount };
    }

    // Casi sin texto: es un escaneo (o solo imágenes). Se transcribe con Claude.
    let transcription: string;
    try {
      transcription = normalizeText(
        await this.transcriber.transcribePdf(bytes),
      );
    } catch (error) {
      throw new ExtractionError(
        'TRANSCRIPTION_FAILED',
        (error as Error).message,
      );
    }
    if (!transcription)
      throw new ExtractionError(
        'NO_CONTENT',
        'El PDF no tiene contenido legible',
      );
    return { text: transcription, pageCount };
  }
}
