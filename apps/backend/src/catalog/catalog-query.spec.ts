import {
  containsPattern,
  decodeCursor,
  encodeCursor,
  normalizeSearch,
} from './catalog-query.js';

describe('búsqueda (RN-5.3)', () => {
  it('recorta y colapsa los espacios', () => {
    expect(normalizeSearch('   jabón   de  avena  ')).toBe('jabón de avena');
  });

  it('el patrón es literal: % y _ del usuario no son comodines', () => {
    expect(containsPattern('100% Natural')).toBe('%100\\% natural%');
    expect(containsPattern('a_b')).toBe('%a\\_b%');
    expect(containsPattern('c:\\ruta')).toBe('%c:\\\\ruta%');
  });

  it('el patrón va en minúsculas (las tildes las quita unaccent en SQL)', () => {
    expect(containsPattern('JABÓN')).toBe('%jabón%');
  });
});

describe('cursor', () => {
  const cursor = {
    publishedAt: new Date('2026-12-01T15:30:45.123Z'),
    id: '0b8a7f1e-2c3d-4e5f-8a9b-0c1d2e3f4a5b',
  };

  it('ida y vuelta conserva la fecha con milisegundos y el id', () => {
    expect(decodeCursor(encodeCursor(cursor))).toEqual(cursor);
  });

  it('es opaco y seguro para una URL', () => {
    expect(encodeCursor(cursor)).toMatch(/^[A-Za-z0-9_-]+$/);
  });

  it.each([
    ['basura', 'no-es-un-cursor'],
    ['sin separador', Buffer.from('2026-12-01').toString('base64url')],
    ['fecha inválida', Buffer.from(`ayer|${cursor.id}`).toString('base64url')],
    [
      'id inválido',
      Buffer.from('2026-12-01T00:00:00.000Z|1 OR 1=1').toString('base64url'),
    ],
    ['vacío', ''],
  ])('rechaza un cursor %s', (_, raw) => {
    expect(decodeCursor(raw)).toBeNull();
  });
});
