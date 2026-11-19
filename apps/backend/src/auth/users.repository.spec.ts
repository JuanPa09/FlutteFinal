import { PrismaService } from '../core/prisma/prisma.service.js';
import { normalizeEmail, UsersRepository } from './users.repository.js';

describe('normalizeEmail (RN-1.1)', () => {
  it('quita espacios y pasa a minúsculas', () => {
    expect(normalizeEmail('  Ana@Ejemplo.COM ')).toBe('ana@ejemplo.com');
  });
});

describe('UsersRepository', () => {
  const prisma = {
    user: { findUnique: vi.fn(), create: vi.fn(), update: vi.fn() },
  };
  const repo = new UsersRepository(prisma as unknown as PrismaService);

  beforeEach(() => vi.clearAllMocks());

  it('busca por correo normalizado', async () => {
    await repo.findByEmail(' ANA@x.com');
    expect(prisma.user.findUnique).toHaveBeenCalledWith({
      where: { email: 'ana@x.com' },
    });
  });

  it('crea el usuario con el correo normalizado', async () => {
    await repo.create({
      email: 'Ana@X.com',
      passwordHash: 'h',
      fullName: 'Ana',
      role: 'CONSUMER',
      businessName: null,
    });
    expect(prisma.user.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ email: 'ana@x.com' }),
    });
  });
});
