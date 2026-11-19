import { JwtService } from '@nestjs/jwt';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  validConsumer,
} from './helpers.js';

const DAY_MS = 24 * 60 * 60 * 1000;

describe('Sesión: /auth/refresh, /auth/logout, /auth/me (spec 001)', () => {
  let ctx: TestContext;
  let accessToken: string;
  let refreshToken: string;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    const res = await ctx
      .http()
      .post('/auth/register')
      .send(validConsumer)
      .expect(201);
    ({ accessToken, refreshToken } = res.body);
  });
  afterAll(() => ctx.app.close());

  const refresh = (token: string) =>
    ctx.http().post('/auth/refresh').send({ refreshToken: token });
  const me = (token?: string) => {
    const req = ctx.http().get('/auth/me');
    return token ? req.set('Authorization', `Bearer ${token}`) : req;
  };

  describe('GET /auth/me', () => {
    it('devuelve el usuario con un access token válido', async () => {
      const res = await me(accessToken).expect(200);
      expect(res.body).toMatchObject({
        email: 'ana@ejemplo.com',
        role: 'CONSUMER',
      });
    });

    it.each([
      ['sin token', undefined],
      ['token inválido', 'no.es.un.jwt'],
    ])('CA-12: responde SESSION_EXPIRED %s', async (_label, token) => {
      const res = await me(token).expect(401);
      expect(res.body).toMatchObject({
        code: 'SESSION_EXPIRED',
        message: 'Tu sesión expiró, vuelve a iniciar sesión',
      });
    });

    it('CA-12: rechaza un access token vencido', async () => {
      const user = await ctx.prisma.user.findFirstOrThrow();
      const expired = await ctx.app
        .get(JwtService)
        .signAsync({ sub: user.id, role: user.role }, { expiresIn: -10 });
      await me(expired).expect(401);
    });
  });

  describe('POST /auth/refresh', () => {
    it('CA-11: entrega un par nuevo y el usuario', async () => {
      const res = await refresh(refreshToken).expect(200);
      expect(res.body.refreshToken).not.toBe(refreshToken);
      expect(res.body.user.email).toBe('ana@ejemplo.com');
      await me(res.body.accessToken).expect(200);
    });

    it('RN-1.6: el nuevo refresh token vence 30 días después (deslizante)', async () => {
      const res = await refresh(refreshToken).expect(200);
      const tokens = await ctx.prisma.refreshToken.findMany({
        where: { revokedAt: null },
      });
      expect(tokens).toHaveLength(1);
      const msLeft = tokens[0].expiresAt.getTime() - Date.now();
      expect(msLeft).toBeGreaterThan(29.9 * DAY_MS);
      expect(res.body.refreshToken).toEqual(expect.any(String));
    });

    it('CA-12: un refresh token vencido responde SESSION_EXPIRED', async () => {
      await ctx.prisma.refreshToken.updateMany({
        data: { expiresAt: new Date(Date.now() - 1000) },
      });
      const res = await refresh(refreshToken).expect(401);
      expect(res.body.code).toBe('SESSION_EXPIRED');
    });

    it('detecta reuso: un token ya rotado invalida todas las sesiones', async () => {
      const first = await refresh(refreshToken).expect(200);
      await refresh(refreshToken).expect(401);
      await refresh(first.body.refreshToken).expect(401);
    });

    it('rechaza un token desconocido', async () => {
      await refresh('token-inventado').expect(401);
    });
  });

  describe('POST /auth/logout', () => {
    it('CA-15: revoca el refresh token y es idempotente', async () => {
      const logout = () =>
        ctx
          .http()
          .post('/auth/logout')
          .set('Authorization', `Bearer ${accessToken}`)
          .send({ refreshToken });
      await logout().expect(204);
      await logout().expect(204);
      await refresh(refreshToken).expect(401);
    });

    it('requiere sesión', async () => {
      await ctx.http().post('/auth/logout').send({ refreshToken }).expect(401);
    });

    it('no revoca tokens de otro usuario', async () => {
      const other = await ctx
        .http()
        .post('/auth/register')
        .send({ ...validConsumer, email: 'otro@ejemplo.com' })
        .expect(201);
      await ctx
        .http()
        .post('/auth/logout')
        .set('Authorization', `Bearer ${other.body.accessToken}`)
        .send({ refreshToken })
        .expect(204);
      await refresh(refreshToken).expect(200);
    });
  });
});
