/** Códigos de fallo de una fuente (plan 003 §6.5). La app los traduce a textos. */
export type SourceFailureCode =
  | 'URL_NOT_ALLOWED'
  | 'NOT_FOUND'
  | 'FETCH_FAILED'
  | 'NO_CONTENT'
  | 'UNSUPPORTED_CONTENT'
  | 'PDF_UNREADABLE'
  | 'PDF_TOO_MANY_PAGES'
  | 'KNOWLEDGE_LIMIT'
  | 'TRANSCRIPTION_FAILED'
  | 'INTERNAL';

/** Error esperado al leer una fuente: se guarda su código y la fuente queda Con error. */
export class ExtractionError extends Error {
  constructor(
    readonly code: SourceFailureCode,
    detail?: string,
  ) {
    super(detail ?? code);
  }
}

export interface ExtractedContent {
  text: string;
  pageCount?: number;
}

/** Transcribe un PDF escaneado (lo implementa el modelo de conocimiento, T4). */
export abstract class PdfTranscriber {
  abstract transcribePdf(bytes: Uint8Array): Promise<string>;
}

/** Limpieza común: sin NUL, saltos de línea normalizados, sin líneas en blanco de más. */
export function normalizeText(text: string): string {
  return (
    text
      // eslint-disable-next-line no-control-regex
      .replace(/\u0000/g, '')
      .replace(/\r\n?/g, '\n')
      .replace(/[ \t]+\n/g, '\n')
      .replace(/\n{3,}/g, '\n\n')
      .trim()
  );
}
