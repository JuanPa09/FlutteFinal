import { HttpStatus, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Prisma, Role, User } from '../generated/prisma/client.js';
import { Clock } from '../core/clock/clock.js';
import { AppException } from '../core/errors/app-exception.js';
import { AuthResponse, PublicUser, toPublicUser } from './auth.types.js';
import { LoginDto } from './dto/login.dto.js';
import { RegisterDto } from './dto/register.dto.js';
import { sessionExpired } from './session-expired.js';
import { PasswordHasher } from './password-hasher.js';
import { TokenService } from './token.service.js';
import { UsersRepository } from './users.repository.js';

const emailTaken = () =>
  new AppException(
    'EMAIL_TAKEN',
    'Ya existe una cuenta con este correo',
    HttpStatus.CONFLICT,
  );

const invalidCredentials = () =>
  new AppException(
    'INVALID_CREDENTIALS',
    'Correo o contraseña incorrectos',
    HttpStatus.UNAUTHORIZED,
  );

const accountLocked = (retryAfterSeconds: number) =>
  new AppException(
    'ACCOUNT_LOCKED',
    'Demasiados intentos fallidos. Inténtalo más tarde',
    HttpStatus.LOCKED,
    { retryAfterSeconds },
  );

@Injectable()
export class AuthService {
  private readonly maxAttempts: number;
  private readonly lockMs: number;

  constructor(
    private readonly users: UsersRepository,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly clock: Clock,
    config: ConfigService,
  ) {
    this.maxAttempts = config.get<number>('LOGIN_MAX_ATTEMPTS') ?? 5;
    this.lockMs = (config.get<number>('LOGIN_LOCK_MINUTES') ?? 15) * 60_000;
  }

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

  /** CA-7, CA-8, CA-9. */
  async login(dto: LoginDto): Promise<AuthResponse> {
    const user = await this.users.findByEmail(dto.email);
    if (!user) {
      await this.hasher.verifyAgainstDummy(dto.password);
      throw invalidCredentials();
    }

    const now = this.clock.now();
    if (user.lockedUntil && user.lockedUntil > now) {
      throw accountLocked(this.secondsUntil(user.lockedUntil, now));
    }

    if (!(await this.hasher.verify(user.passwordHash, dto.password))) {
      return this.registerFailure(user, now);
    }

    if (user.failedLoginAttempts > 0 || user.lockedUntil) {
      await this.users.resetLoginAttempts(user.id);
    }
    return { ...(await this.tokens.issue(user)), user: toPublicUser(user) };
  }

  /** CA-11: renueva la sesión y devuelve el usuario actualizado. */
  async refresh(refreshToken: string): Promise<AuthResponse> {
    const { user, ...tokens } = await this.tokens.rotate(refreshToken);
    return { ...tokens, user: toPublicUser(user) };
  }

  /** CA-15 */
  logout(refreshToken: string, userId: string): Promise<void> {
    return this.tokens.revoke(refreshToken, userId);
  }

  async me(userId: string): Promise<PublicUser> {
    const user = await this.users.findById(userId);
    if (!user) throw sessionExpired();
    return toPublicUser(user);
  }

  private async registerFailure(user: User, now: Date): Promise<never> {
    const attempts = await this.users.incrementFailedAttempts(user.id);
    if (attempts >= this.maxAttempts) {
      const until = new Date(now.getTime() + this.lockMs);
      await this.users.lock(user.id, until);
      throw accountLocked(this.secondsUntil(until, now));
    }
    throw invalidCredentials();
  }

  private secondsUntil(until: Date, now: Date): number {
    return Math.ceil((until.getTime() - now.getTime()) / 1000);
  }
}
