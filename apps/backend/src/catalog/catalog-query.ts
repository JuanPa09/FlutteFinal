/**
 * Piezas puras de la búsqueda y la paginación de Explorar (spec 005, plan §4.1).
 */

export const CATALOG_PAGE_SIZE = 20;
export const MIN_SEARCH_LENGTH = 2;
export const MAX_SEARCH_LENGTH = 100;

/** RN-5.3: sin espacios alrededor y con los espacios internos colapsados. */
export function normalizeSearch(raw: string): string {
  return raw.trim().replace(/\s+/g, ' ');
}

/**
 * Patrón para `LIKE … ESCAPE '\'`: el texto del usuario se busca literal (un `%` o `_`
 * escrito por el consumidor no es un comodín). Las tildes las quita `unaccent` en SQL.
 */
export function containsPattern(search: string): string {
  const escaped = search.toLowerCase().replace(/[\\%_]/g, (c) => `\\${c}`);
  return `%${escaped}%`;
}

export interface CatalogCursor {
  publishedAt: Date;
  id: string;
}

/** Cursor opaco: base64url de `publishedAt|id` (orden `publishedAt DESC, id DESC`). */
export function encodeCursor(cursor: CatalogCursor): string {
  return Buffer.from(
    `${cursor.publishedAt.toISOString()}|${cursor.id}`,
    'utf8',
  ).toString('base64url');
}

/** `null` si el cursor no tiene la forma esperada (la API responde 400). */
export function decodeCursor(raw: string): CatalogCursor | null {
  const text = Buffer.from(raw, 'base64url').toString('utf8');
  const separator = text.indexOf('|');
  if (separator <= 0) return null;
  const publishedAt = new Date(text.slice(0, separator));
  const id = text.slice(separator + 1);
  if (Number.isNaN(publishedAt.getTime()) || !/^[0-9a-f-]{36}$/i.test(id)) {
    return null;
  }
  return { publishedAt, id };
}
