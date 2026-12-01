/**
 * Almacenamiento de archivos subidos (plan 002 §4.1).
 * Las claves son rutas lógicas como `agents/{agentId}/{sourceId}`.
 * Ninguna implementación sirve los archivos por HTTP (RN-2.7).
 */
export abstract class FileStorage {
  abstract save(key: string, bytes: Uint8Array): Promise<void>;
  abstract read(key: string): Promise<Buffer>;
  /** Idempotente: no falla si no existe. */
  abstract delete(key: string): Promise<void>;
  /** Borra todo lo que esté bajo `prefix/`. Idempotente. */
  abstract deletePrefix(prefix: string): Promise<void>;
}

/** Solo letras, números, `-`, `_`, `.` y `/`; sin segmentos vacíos, `.` ni `..`. */
const SAFE_KEY = /^[A-Za-z0-9_.-]+(\/[A-Za-z0-9_.-]+)*\/?$/;

export function assertSafeKey(key: string): void {
  const segments = key.split('/').filter(Boolean);
  if (!SAFE_KEY.test(key) || segments.some((s) => s === '.' || s === '..')) {
    throw new Error(`Clave de almacenamiento inválida: ${key}`);
  }
}
