import { mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import { dirname, resolve, sep } from 'node:path';
import { assertSafeKey, FileStorage } from './file-storage.js';

/** Guarda los archivos en disco bajo `rootDir` (desarrollo / MVP). */
export class LocalFileStorage extends FileStorage {
  private readonly root: string;

  constructor(rootDir: string) {
    super();
    this.root = resolve(rootDir);
  }

  async save(key: string, bytes: Uint8Array): Promise<void> {
    const path = this.pathFor(key);
    await mkdir(dirname(path), { recursive: true });
    await writeFile(path, bytes);
  }

  read(key: string): Promise<Buffer> {
    return readFile(this.pathFor(key));
  }

  async delete(key: string): Promise<void> {
    await rm(this.pathFor(key), { force: true });
  }

  async deletePrefix(prefix: string): Promise<void> {
    await rm(this.pathFor(prefix), { recursive: true, force: true });
  }

  /** Defensa en profundidad contra path traversal: la ruta final debe quedar dentro de root. */
  private pathFor(key: string): string {
    assertSafeKey(key);
    const path = resolve(this.root, key);
    if (path === this.root || !path.startsWith(this.root + sep)) {
      throw new Error(`Clave fuera del almacenamiento: ${key}`);
    }
    return path;
  }
}
