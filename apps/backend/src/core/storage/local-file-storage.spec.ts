import { mkdtemp, readdir, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { LocalFileStorage } from './local-file-storage.js';

describe('LocalFileStorage', () => {
  let root: string;
  let storage: LocalFileStorage;

  beforeEach(async () => {
    root = await mkdtemp(join(tmpdir(), 'docagents-storage-'));
    storage = new LocalFileStorage(root);
  });
  afterEach(() => rm(root, { recursive: true, force: true }));

  it('guarda y lee un archivo creando las carpetas', async () => {
    await storage.save('agents/a1/s1', new TextEncoder().encode('hola'));
    expect((await storage.read('agents/a1/s1')).toString()).toBe('hola');
  });

  it('RN-2.8: delete es permanente e idempotente', async () => {
    await storage.save('agents/a1/s1', new Uint8Array([1]));
    await storage.delete('agents/a1/s1');
    await storage.delete('agents/a1/s1');
    await expect(storage.read('agents/a1/s1')).rejects.toThrow();
  });

  it('deletePrefix borra todo lo del agente y nada más', async () => {
    await storage.save('agents/a1/s1', new Uint8Array([1]));
    await storage.save('agents/a1/s2', new Uint8Array([2]));
    await storage.save('agents/a2/s1', new Uint8Array([3]));

    await storage.deletePrefix('agents/a1/');

    expect(await readdir(join(root, 'agents'))).toEqual(['a2']);
  });

  it.each([
    '../fuera',
    'agents/../../etc/passwd',
    '/etc/passwd',
    'agents/./a1',
    'agents//a1',
    'agents\\a1',
    'agents/a1 s1',
    '',
    '..',
  ])('rechaza la clave peligrosa %j', async (key) => {
    await expect(storage.save(key, new Uint8Array([1]))).rejects.toThrow();
  });

  it('no permite borrar la raíz del almacenamiento', async () => {
    await expect(storage.deletePrefix('.')).rejects.toThrow();
  });
});
