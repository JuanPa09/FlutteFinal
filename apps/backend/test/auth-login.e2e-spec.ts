import {
  createTestApp,
  resetDatabase,
  TestContext,
  validConsumer,
} from './helpers.js';

describe('POST /auth/login (spec 001)', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    await ctx.http().post('/auth/register').send(validConsumer).expect(201);
  });
  afterAll(() => ctx.app.close());

  const login = (email: string, password: string) =>
    ctx.http().post('/auth/login').send({ email, password });

  it('CA-7: inicia sesión y devuelve el rol para redirigir', async () => {
    const res = await login('ana@ejemplo.com', 'Secreta123').expect(200);
    expect(res.body.accessToken).toEqual(expect.any(String));
    expect(res.body.refreshToken).toEqual(expect.any(String));
    expect(res.body.user.role).toBe('CONSUMER');
  });

  it('RN-1.1: el correo no distingue mayúsculas ni espacios', async () => {
    await login('  ANA@Ejemplo.com ', 'Secreta123').expect(200);
  });

  it('CA-8: responde igual para contraseña errónea y correo inexistente', async () => {
    const wrong = await login('ana@ejemplo.com', 'Incorrecta1').expect(401);
    const unknown = await login('nadie@ejemplo.com', 'Secreta123').expect(401);
    expect(wrong.body).toEqual(unknown.body);
    expect(wrong.body).toEqual({
      code: 'INVALID_CREDENTIALS',
      message: 'Correo o contraseña incorrectos',
      details: {},
    });
  });

  it('CA-9: bloquea la cuenta tras 5 intentos fallidos', async () => {
    for (let i = 0; i < 4; i++) {
      await login('ana@ejemplo.com', 'Incorrecta1').expect(401);
    }
    const locked = await login('ana@ejemplo.com', 'Incorrecta1').expect(423);
    expect(locked.body.code).toBe('ACCOUNT_LOCKED');
    expect(locked.body.details.retryAfterSeconds).toBeGreaterThan(890);

    const stillLocked = await login('ana@ejemplo.com', 'Secreta123').expect(
      423,
    );
    expect(stillLocked.body.code).toBe('ACCOUNT_LOCKED');
  });

  it('rechaza campos vacíos con VALIDATION_ERROR', async () => {
    const res = await login('', '').expect(400);
    expect(res.body.code).toBe('VALIDATION_ERROR');
  });
});
