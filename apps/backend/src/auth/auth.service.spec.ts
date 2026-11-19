import { ConfigService } from '@nestjs/config';
import { User } from '../generated/prisma/client.js';
import { Clock } from '../core/clock/clock.js';
import { AppException } from '../core/errors/app-exception.js';
import { AuthService } from './auth.service.js';
import { PasswordHasher } from './password-hasher.js';
import { TokenService } from './token.service.js';
import { UsersRepository } from './users.repository.js';

class FakeClock extends Clock {
  current = new Date('2026-11-19T10:00:00Z');
  now(): Date {
    return new Date(this.current);
  }
  advanceMinutes(minutes: number): void {
    this.current = new Date(this.current.getTime() + minutes * 60_000);
  }
}

/** Repositorio en memoria con un único usuario cuya contraseña es "Correcta1". */
class FakeUsers {
  user: User = {
    id: 'u1',
    email: 'ana@x.com',
    passwordHash: 'hash:Correcta1',
    fullName: 'Ana',
    role: 'CONSUMER',
    businessName: null,
    failedLoginAttempts: 0,
    lockedUntil: null,
    createdAt: new Date(),
    updatedAt: new Date(),
  };
  findByEmail = vi.fn(async (email: string) =>
    email === this.user.email ? { ...this.user } : null,
  );
  incrementFailedAttempts = vi.fn(async () => ++this.user.failedLoginAttempts);
  lock = vi.fn(async (_id: string, until: Date) => {
    this.user.failedLoginAttempts = 0;
    this.user.lockedUntil = until;
  });
  resetLoginAttempts = vi.fn(async () => {
    this.user.failedLoginAttempts = 0;
    this.user.lockedUntil = null;
  });
}

const fakeHasher = {
  verify: vi.fn(
    async (hash: string, plain: string) => hash === `hash:${plain}`,
  ),
  verifyAgainstDummy: vi.fn(async () => false as const),
};
const fakeTokens = {
  issue: vi.fn(async () => ({ accessToken: 'a', refreshToken: 'r' })),
};
const config = {
  get: (key: string) =>
    ({ LOGIN_MAX_ATTEMPTS: 5, LOGIN_LOCK_MINUTES: 15 })[key],
} as unknown as ConfigService;

async function expectError(promise: Promise<unknown>): Promise<AppException> {
  const error = await promise.then(
    () => {
      throw new Error('se esperaba un error');
    },
    (e: unknown) => e,
  );
  expect(error).toBeInstanceOf(AppException);
  return error as AppException;
}

describe('AuthService.login', () => {
  let users: FakeUsers;
  let clock: FakeClock;
  let service: AuthService;

  beforeEach(() => {
    vi.clearAllMocks();
    users = new FakeUsers();
    clock = new FakeClock();
    service = new AuthService(
      users as unknown as UsersRepository,
      fakeHasher as unknown as PasswordHasher,
      fakeTokens as unknown as TokenService,
      clock,
      config,
    );
  });

  const login = (password: string, email = 'ana@x.com') =>
    service.login({ email, password });

  it('CA-7: devuelve tokens y usuario con credenciales correctas', async () => {
    const result = await login('Correcta1');
    expect(result.accessToken).toBe('a');
    expect(result.user.email).toBe('ana@x.com');
  });

  it('CA-8: mismo error para correo inexistente y contraseña errónea', async () => {
    const wrongPassword = await expectError(login('Mala1234'));
    const unknownEmail = await expectError(login('Correcta1', 'nadie@x.com'));
    expect(wrongPassword.code).toBe('INVALID_CREDENTIALS');
    expect(unknownEmail.code).toBe('INVALID_CREDENTIALS');
    expect(wrongPassword.message).toBe(unknownEmail.message);
    expect(fakeHasher.verifyAgainstDummy).toHaveBeenCalledOnce();
  });

  it('CA-9: bloquea al quinto intento fallido y avisa cuánto falta', async () => {
    for (let i = 0; i < 4; i++) {
      expect((await expectError(login('Mala1234'))).code).toBe(
        'INVALID_CREDENTIALS',
      );
    }
    const fifth = await expectError(login('Mala1234'));
    expect(fifth.code).toBe('ACCOUNT_LOCKED');
    expect(fifth.details).toEqual({ retryAfterSeconds: 900 });
  });

  it('CA-9: mientras está bloqueada rechaza incluso la contraseña correcta', async () => {
    for (let i = 0; i < 5; i++) await expectError(login('Mala1234'));
    clock.advanceMinutes(5);
    const error = await expectError(login('Correcta1'));
    expect(error.code).toBe('ACCOUNT_LOCKED');
    expect(error.details).toEqual({ retryAfterSeconds: 600 });
  });

  it('CA-9: a los 15 minutos permite entrar y reinicia el contador', async () => {
    for (let i = 0; i < 5; i++) await expectError(login('Mala1234'));
    clock.advanceMinutes(15);
    await expect(login('Correcta1')).resolves.toBeDefined();
    expect(users.user.lockedUntil).toBeNull();
    expect(users.user.failedLoginAttempts).toBe(0);
  });

  it('un login exitoso reinicia los intentos fallidos previos', async () => {
    await expectError(login('Mala1234'));
    await expectError(login('Mala1234'));
    await login('Correcta1');
    expect(users.resetLoginAttempts).toHaveBeenCalledOnce();
    expect(users.user.failedLoginAttempts).toBe(0);
  });
});
