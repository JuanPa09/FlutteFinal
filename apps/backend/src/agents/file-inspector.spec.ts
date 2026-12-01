import { inspectFile, sanitizeFileName } from './file-inspector.js';

const text = (s: string) => new TextEncoder().encode(s);
const bytes = (...values: number[]) => new Uint8Array(values);
const minimalPdf = text('%PDF-1.7\n1 0 obj << /Type /Catalog >> endobj\n%%EOF');

describe('inspectFile', () => {
  describe('formatos aceptados (RN-2.4)', () => {
    it.each([
      ['catalogo.pdf', minimalPdf, 'application/pdf'],
      ['Manual.PDF', minimalPdf, 'application/pdf'],
      ['notas.txt', text('Hola mundo\n'), 'text/plain'],
      ['guia.md', text('# Título\n\n- punto'), 'text/markdown'],
      ['guia.markdown', text('# Título'), 'text/markdown'],
      ['productos.csv', text('nombre,precio\nJabón,12.50\n'), 'text/csv'],
    ])('%s → %s', (name, content, mime) => {
      expect(inspectFile(name, content)).toEqual({
        ok: true,
        mimeType: mime,
        displayName: name,
      });
    });

    it('acepta un PDF con bytes extra antes de la cabecera', () => {
      const withJunk = new Uint8Array([
        ...bytes(0xef, 0xbb, 0xbf, 0x0a),
        ...minimalPdf,
      ]);
      expect(inspectFile('a.pdf', withJunk).ok).toBe(true);
    });

    it('acepta texto UTF-8 con BOM', () => {
      expect(
        inspectFile(
          'a.txt',
          new Uint8Array([0xef, 0xbb, 0xbf, ...text('Hola')]),
        ).ok,
      ).toBe(true);
    });

    it('acepta un CSV en Latin-1 / Windows-1252 (exportado de Excel)', () => {
      // "Jabón,12" con ó = 0xF3 en Latin-1 (UTF-8 inválido)
      const latin1 = bytes(
        0x4a,
        0x61,
        0x62,
        0xf3,
        0x6e,
        0x2c,
        0x31,
        0x32,
        0x0d,
        0x0a,
      );
      expect(inspectFile('productos.csv', latin1).ok).toBe(true);
    });
  });

  describe('CA-12: extensión no permitida', () => {
    it.each([
      'foto.jpg',
      'tabla.xlsx',
      'doc.docx',
      'script.sh',
      'sin-extension',
      'pdf',
    ])('%s → UNSUPPORTED_FILE_TYPE', (name) => {
      expect(inspectFile(name, text('x'))).toEqual({
        ok: false,
        error: 'UNSUPPORTED_FILE_TYPE',
      });
    });
  });

  describe('CA-14: el contenido no corresponde a la extensión', () => {
    it('un ejecutable renombrado a .pdf', () => {
      const exe = bytes(0x4d, 0x5a, 0x90, 0x00, 0x03, 0x00, 0x00, 0x00); // "MZ"
      expect(inspectFile('factura.pdf', exe)).toEqual({
        ok: false,
        error: 'FILE_CONTENT_MISMATCH',
      });
    });

    it('un PNG renombrado a .txt', () => {
      const png = bytes(
        0x89,
        0x50,
        0x4e,
        0x47,
        0x0d,
        0x0a,
        0x1a,
        0x0a,
        0x00,
        0x00,
      );
      expect(inspectFile('notas.txt', png)).toEqual({
        ok: false,
        error: 'FILE_CONTENT_MISMATCH',
      });
    });

    it('un PDF renombrado a .csv', () => {
      const pdfBinary = new Uint8Array([...minimalPdf, 0x00, 0x01, 0x02]);
      expect(inspectFile('datos.csv', pdfBinary)).toEqual({
        ok: false,
        error: 'FILE_CONTENT_MISMATCH',
      });
    });

    it('un texto con demasiados caracteres de control', () => {
      const noisy = new Uint8Array(100).fill(0x41);
      for (let i = 0; i < 5; i++) noisy[i * 10] = 0x01;
      expect(inspectFile('a.txt', noisy).ok).toBe(false);
    });
  });

  it('un archivo vacío → EMPTY_FILE', () => {
    expect(inspectFile('vacio.txt', new Uint8Array())).toEqual({
      ok: false,
      error: 'EMPTY_FILE',
    });
  });
});

describe('sanitizeFileName', () => {
  it.each([
    ['../../etc/passwd.txt', 'passwd.txt'],
    ['C:\\Users\\ana\\catalogo.pdf', 'catalogo.pdf'],
    ['cat\u0000alo\ngo.pdf', 'catalogo.pdf'],
    ['   ', 'archivo'],
    ['', 'archivo'],
  ])('%j → %j', (input, expected) => {
    expect(sanitizeFileName(input)).toBe(expected);
  });

  it('recorta a 255 caracteres conservando la extensión', () => {
    const result = sanitizeFileName(`${'a'.repeat(300)}.pdf`);
    expect(result).toHaveLength(255);
    expect(result.endsWith('.pdf')).toBe(true);
  });
});
