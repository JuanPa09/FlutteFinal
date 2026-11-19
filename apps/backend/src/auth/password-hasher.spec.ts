import { PasswordHasher } from './password-hasher.js';

describe('PasswordHasher (RN-1.7)', () => {
  const hasher = new PasswordHasher();

  it('genera un hash argon2id que no contiene la contraseña', async () => {
    const hash = await hasher.hash('Secreta123');
    expect(hash.startsWith('$argon2id$')).toBe(true);
    expect(hash).not.toContain('Secreta123');
  });

  it('verifica la contraseña correcta y rechaza la incorrecta', async () => {
    const hash = await hasher.hash('Secreta123');
    await expect(hasher.verify(hash, 'Secreta123')).resolves.toBe(true);
    await expect(hasher.verify(hash, 'Otra12345')).resolves.toBe(false);
  });

  it('devuelve false ante un hash corrupto en lugar de lanzar', async () => {
    await expect(hasher.verify('no-es-un-hash', 'x')).resolves.toBe(false);
  });

  it('verifyAgainstDummy siempre devuelve false', async () => {
    await expect(hasher.verifyAgainstDummy('Secreta123')).resolves.toBe(false);
  });
});
