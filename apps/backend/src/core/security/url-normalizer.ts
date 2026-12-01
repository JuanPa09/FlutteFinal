export class InvalidUrlError extends Error {}

const MAX_URL_LENGTH = 2048;

/**
 * Normaliza una URL ingresada por un usuario (spec 002, CA-16 y CA-18).
 *
 * - Solo `http`/`https` bien formadas.
 * - Esquema y host en minúsculas; sin puerto por defecto; sin fragmento `#…`
 *   (no cambia la página). La ruta y la query conservan sus mayúsculas.
 */
export function normalizeUrl(raw: string): string {
  const input = raw.trim();
  if (!input || input.length > MAX_URL_LENGTH) {
    throw new InvalidUrlError('URL vacía o demasiado larga');
  }

  let url: URL;
  try {
    url = new URL(input);
  } catch {
    throw new InvalidUrlError('URL mal formada');
  }

  if (url.protocol !== 'http:' && url.protocol !== 'https:') {
    throw new InvalidUrlError('Solo se aceptan http y https');
  }
  if (!url.hostname) {
    throw new InvalidUrlError('La URL no tiene dominio');
  }

  url.hash = '';
  return url.href;
}
