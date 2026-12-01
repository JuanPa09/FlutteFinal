import {
  ExtractedContent,
  ExtractionError,
  normalizeText,
} from './extraction.types.js';

const UTF8_BOM = [0xef, 0xbb, 0xbf];

/**
 * CA-4: TXT, Markdown y CSV en UTF-8 o en Windows-1252 (CSV de Excel en Windows: "Jabón").
 * Se intenta UTF-8 estricto; si los bytes no son UTF-8 válido, se usa Windows-1252.
 */
export function decodeText(bytes: Uint8Array): string {
  const body = UTF8_BOM.every((b, i) => bytes[i] === b)
    ? bytes.subarray(3)
    : bytes;
  try {
    return new TextDecoder('utf-8', { fatal: true }).decode(body);
  } catch {
    return new TextDecoder('windows-1252').decode(body);
  }
}

export function extractTextFile(bytes: Uint8Array): ExtractedContent {
  const text = normalizeText(decodeText(bytes));
  if (!text)
    throw new ExtractionError('NO_CONTENT', 'El archivo no tiene texto');
  return { text };
}
