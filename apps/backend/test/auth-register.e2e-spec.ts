import {
  createTestApp,
  resetDatabase,
  TestContext,
  validAdmin,
  validConsumer,
} from './helpers.js';

describe('POST /auth/register (spec 001)', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  beforeEach(() => resetDatabase(ctx.prisma));
  afterAll(() => ctx.app.close());

  const register = (body: object) =>
    ctx.http().post('/auth/register').send(body);

  it('CA-3: crea un consumidor y devuelve tokens y usuario público', async () => {
    const res = await register(validConsumer).expect(201);

    expect(res.body.accessToken).toEqual(expect.any(String));
    expect(res.body.refreshToken).toEqual(expect.any(String));
    expect(res.body.user).toEqual({
      id: expect.any(String),
      email: 'ana@ejemplo.com',
      fullName: 'Ana Pérez',
      role: 'CONSUMER',
      businessName: null,
    });
    expect(res.body.user.passwordHash).toBeUndefined();
  });

  it('CA-2: crea un admin con nombre del negocio', async () => {
    const res = await register(validAdmin).expect(201);
    expect(res.body.user).toMatchObject({
      role: 'ADMIN',
      businessName: 'Tienda Natural',
    });
  });

  it('CA-2: rechaza un admin sin nombre del negocio', async () => {
    const { businessName: _omit, ...withoutBusiness } = validAdmin;
    const res = await register(withoutBusiness).expect(400);
    expect(res.body.code).toBe('VALIDATION_ERROR');
    expect(res.body.details.fields.businessName).toBeDefined();
  });

  it('ignora el nombre del negocio de un consumidor', async () => {
    const res = await register({
      ...validConsumer,
      businessName: 'X Store',
    }).expect(201);
    expect(res.body.user.businessName).toBeNull();
  });

  it('CA-4 / RN-1.1: rechaza un correo ya registrado aunque cambien mayúsculas', async () => {
    await register(validConsumer).expect(201);
    const res = await register({
      ...validConsumer,
      email: '  ANA@Ejemplo.com ',
    }).expect(409);
    expect(res.body).toMatchObject({
      code: 'EMAIL_TAKEN',
      message: 'Ya existe una cuenta con este correo',
    });
  });

  it.each([
    ['contraseña sin número', { password: 'SoloLetras' }, 'password'],
    ['contraseña corta', { password: 'Ab1' }, 'password'],
    ['correo inválido', { email: 'no-es-correo' }, 'email'],
    ['nombre muy corto', { fullName: 'A' }, 'fullName'],
    ['rol inexistente', { role: 'SUPERADMIN' }, 'role'],
  ])(
    'CA-5: rechaza %s con error por campo',
    async (_label, override, field) => {
      const res = await register({ ...validConsumer, ...override }).expect(400);
      expect(res.body.code).toBe('VALIDATION_ERROR');
      expect(res.body.details.fields[field]).toBeDefined();
    },
  );

  it('no permite colar campos internos', async () => {
    const res = await register({
      ...validConsumer,
      failedLoginAttempts: -100,
    }).expect(400);
    expect(res.body.code).toBe('VALIDATION_ERROR');
  });

  it('RN-1.7: guarda la contraseña como hash argon2id', async () => {
    await register(validConsumer).expect(201);
    const user = await ctx.prisma.user.findUniqueOrThrow({
      where: { email: 'ana@ejemplo.com' },
    });
    expect(user.passwordHash.startsWith('$argon2id$')).toBe(true);
    expect(user.passwordHash).not.toContain(validConsumer.password);
  });

  it('guarda solo el hash del refresh token', async () => {
    const res = await register(validConsumer).expect(201);
    const tokens = await ctx.prisma.refreshToken.findMany();
    expect(tokens).toHaveLength(1);
    expect(tokens[0].tokenHash).not.toBe(res.body.refreshToken);
  });
});
