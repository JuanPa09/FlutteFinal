/**
 * Decide si un archivo subido es aceptable por **extensión y contenido**
 * (spec 002: CA-12, CA-14, RN-2.4). Función pura, sin E/S.
 */

export type AcceptedMime =
  'application/pdf' | 'text/plain' | 'text/markdown' | 'text/csv';

export type FileInspection =
  | { ok: true; mimeType: AcceptedMime; displayName: string }
  | {
      ok: false;
      error: 'UNSUPPORTED_FILE_TYPE' | 'FILE_CONTENT_MISMATCH' | 'EMPTY_FILE';
    };

const MIME_BY_EXTENSION: Record<string, AcceptedMime> = {
  pdf: 'application/pdf',
  txt: 'text/plain',
  md: 'text/markdown',
  markdown: 'text/markdown',
  csv: 'text/csv',
};

const PDF_MAGIC = [0x25, 0x50, 0x44, 0x46, 0x2d]; // "%PDF-"
/** La especificación de PDF permite basura antes de la cabecera dentro del primer KB. */
const PDF_HEADER_WINDOW = 1024;
/** Se analizan los primeros 64 KB para decidir si es texto. */
const TEXT_SAMPLE_BYTES = 64 * 1024;
/** Máximo de caracteres de control tolerados en un texto real. */
const MAX_CONTROL_RATIO = 0.01;
const MAX_NAME_LENGTH = 255;

export function inspectFile(
  originalName: string,
  bytes: Uint8Array,
): FileInspection {
  const displayName = sanitizeFileName(originalName);
  const extension = displayName.includes('.')
    ? displayName.split('.').pop()!.toLowerCase()
    : '';
  const mimeType = MIME_BY_EXTENSION[extension];

  if (!mimeType) return { ok: false, error: 'UNSUPPORTED_FILE_TYPE' };
  if (bytes.length === 0) return { ok: false, error: 'EMPTY_FILE' };

  const matches =
    mimeType === 'application/pdf' ? looksLikePdf(bytes) : looksLikeText(bytes);
  return matches
    ? { ok: true, mimeType, displayName }
    : { ok: false, error: 'FILE_CONTENT_MISMATCH' };
}

function looksLikePdf(bytes: Uint8Array): boolean {
  const limit = Math.min(bytes.length - PDF_MAGIC.length, PDF_HEADER_WINDOW);
  for (let start = 0; start <= limit; start++) {
    if (PDF_MAGIC.every((byte, i) => bytes[start + i] === byte)) return true;
  }
  return false;
}

/**
 * Texto = sin bytes NUL y casi sin caracteres de control.
 * No se exige UTF-8: un CSV exportado de Excel suele venir en Windows-1252/Latin-1
 * ("Jabón", "Niño") y debe aceptarse. La decodificación correcta es tarea de la spec 003.
 */
function looksLikeText(bytes: Uint8Array): boolean {
  const sample = bytes.subarray(0, TEXT_SAMPLE_BYTES);
  let controls = 0;
  for (const byte of sample) {
    if (byte === 0x00) return false;
    const isAllowedWhitespace =
      byte === 0x09 || byte === 0x0a || byte === 0x0c || byte === 0x0d;
    if ((byte < 0x20 && !isAllowedWhitespace) || byte === 0x7f) controls++;
  }
  return controls / sample.length <= MAX_CONTROL_RATIO;
}

/** Solo para mostrar: sin rutas ni caracteres de control. Nunca se usa como ruta en disco. */
export function sanitizeFileName(name: string): string {
  const base = name.split(/[/\\]/).pop() ?? '';
  // eslint-disable-next-line no-control-regex
  const clean = base.replace(/[\u0000-\u001f\u007f]/g, '').trim();
  if (!clean) return 'archivo';
  if (clean.length <= MAX_NAME_LENGTH) return clean;

  const dot = clean.lastIndexOf('.');
  const extension = dot > 0 ? clean.slice(dot) : '';
  return clean.slice(0, MAX_NAME_LENGTH - extension.length) + extension;
}
