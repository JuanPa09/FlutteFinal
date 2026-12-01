import { ExtractionError } from './extraction.types.js';
import { decodeText, extractTextFile } from './text-file.extractor.js';

describe('decodeText (CA-4)', () => {
  it('lee UTF-8', () => {
    expect(decodeText(new TextEncoder().encode('Jabón de avena, niño'))).toBe(
      'Jabón de avena, niño',
    );
  });

  it('quita el BOM de UTF-8', () => {
    const bytes = new Uint8Array([
      0xef,
      0xbb,
      0xbf,
      ...new TextEncoder().encode('Hola'),
    ]);
    expect(decodeText(bytes)).toBe('Hola');
  });

  it('lee Windows-1252 (CSV de Excel) cuando no es UTF-8 válido', () => {
    // "Jabón,Niño,€5" en Windows-1252
    const bytes = new Uint8Array([
      0x4a, 0x61, 0x62, 0xf3, 0x6e, 0x2c, 0x4e, 0x69, 0xf1, 0x6f, 0x2c, 0x80,
      0x35,
    ]);
    expect(decodeText(bytes)).toBe('Jabón,Niño,€5');
  });
});

describe('extractTextFile', () => {
  it('normaliza saltos de línea y espacios', () => {
    const { text } = extractTextFile(
      new TextEncoder().encode('a  \r\nb\r\n\r\n\r\n\r\nc\n'),
    );
    expect(text).toBe('a\nb\n\nc');
  });

  it('un archivo solo con espacios → NO_CONTENT', () => {
    expect(() => extractTextFile(new TextEncoder().encode('  \n\n '))).toThrow(
      ExtractionError,
    );
  });
});
