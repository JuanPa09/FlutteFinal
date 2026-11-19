import { Controller, Get } from '@nestjs/common';
import { getOptionsToken } from '@nestjs/throttler';
import { Roles } from '../src/auth/decorators/roles.decorator.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Rutas de prueba: las features 002+ usarán @Roles en sus controladores reales. */
@Controller('test-roles')
class RolesTestController {
  @Roles('ADMIN')
  @Get('admin')
  admin() {
    return { area: 'admin' };
  }

  @Roles('CONSUMER')
  @Get('consumer')
  consumer() {
    return { area: 'consumer' };
  }
}

describe('CA-14: autorización por rol en el servidor', () => {
  let ctx: TestContext;
  let adminToken: string;
  let consumerToken: string;

  beforeAll(async () => {
    ctx = await createTestApp({ controllers: [RolesTestController] });
    await resetDatabase(ctx.prisma);
    adminToken = (
      await ctx.http().post('/auth/register').send(validAdmin).expect(201)
    ).body.accessToken;
    consumerToken = (
      await ctx.http().post('/auth/register').send(validConsumer).expect(201)
    ).body.accessToken;
  });
  afterAll(() => ctx.app.close());

  const get = (path: string, token: string) =>
    ctx.http().get(path).set('Authorization', `Bearer ${token}`);

  it('cada rol accede a su área', async () => {
    await get('/test-roles/admin', adminToken).expect(200);
    await get('/test-roles/consumer', consumerToken).expect(200);
  });

  it('un rol no accede al área del otro (403 FORBIDDEN)', async () => {
    const res = await get('/test-roles/admin', consumerToken).expect(403);
    expect(res.body.code).toBe('FORBIDDEN');
    await get('/test-roles/consumer', adminToken).expect(403);
  });

  it('sin sesión responde 401 antes de evaluar el rol', async () => {
    await ctx.http().get('/test-roles/admin').expect(401);
  });
});

describe('Throttling en /auth/login', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp({
      customize: (builder) =>
        builder
          .overrideProvider(getOptionsToken())
          .useValue([{ name: 'auth', ttl: 60_000, limit: 3 }]),
    });
  });
  afterAll(() => ctx.app.close());

  it('responde 429 TOO_MANY_REQUESTS al superar el límite', async () => {
    const attempt = () =>
      ctx
        .http()
        .post('/auth/login')
        .send({ email: 'x@x.com', password: 'Secreta123' });
    for (let i = 0; i < 3; i++) await attempt().expect(401);
    const res = await attempt().expect(429);
    expect(res.body.code).toBe('TOO_MANY_REQUESTS');
  });
});
