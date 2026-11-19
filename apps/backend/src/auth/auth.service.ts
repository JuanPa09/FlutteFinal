import { HttpStatus, Injectable } from '@nestjs/common';
import { Prisma, Role } from '../generated/prisma/client.js';
import { AppException } from '../core/errors/app-exception.js';
import { AuthResponse, toPublicUser } from './auth.types.js';
import { RegisterDto } from './dto/register.dto.js';
import { PasswordHasher } from './password-hasher.js';
import { TokenService } from './token.service.js';
import { UsersRepository } from './users.repository.js';

const emailTaken = () =>
  new AppException(
    'EMAIL_TAKEN',
    'Ya existe una cuenta con este correo',
    HttpStatus.CONFLICT,
  );

@Injectable()
export class AuthService {
  constructor(
    private readonly users: UsersRepository,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
  ) {}

  /** CA-2, CA-3, CA-4. El rol queda fijo desde aquí (RN-1.5). */
  async register(dto: RegisterDto): Promise<AuthResponse> {
    if (await this.users.findByEmail(dto.email)) {
      throw emailTaken();
    }

    try {
      const user = await this.users.create({
        email: dto.email,
        passwordHash: await this.hasher.hash(dto.password),
        fullName: dto.fullName,
        role: dto.role,
        businessName:
          dto.role === Role.ADMIN ? (dto.businessName ?? null) : null,
      });
      return { ...(await this.tokens.issue(user)), user: toPublicUser(user) };
    } catch (error) {
      // Carrera entre dos registros simultáneos con el mismo correo.
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw emailTaken();
      }
      throw error;
    }
  }
}
