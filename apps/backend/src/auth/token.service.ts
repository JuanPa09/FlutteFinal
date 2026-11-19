import { createHash, randomBytes } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { User } from '../generated/prisma/client.js';
import { Clock } from '../core/clock/clock.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { AccessTokenPayload, AuthTokens } from './auth.types.js';
import { sessionExpired } from './session-expired.js';

const DAY_MS = 24 * 60 * 60 * 1000;

export function hashToken(token: string): string {
  return createHash('sha256').update(token).digest('hex');
}

/**
 * Emite el access token (JWT corto) y el refresh token (opaco, rotativo).
 * Solo se guarda el hash SHA-256 del refresh token.
 */
@Injectable()
export class TokenService {
  constructor(
    private readonly jwt: JwtService,
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
    private readonly clock: Clock,
  ) {}

  async issue(user: Pick<User, 'id' | 'role'>): Promise<AuthTokens> {
    const payload: AccessTokenPayload = { sub: user.id, role: user.role };
    const accessToken = await this.jwt.signAsync(payload);
    const refreshToken = randomBytes(32).toString('base64url');

    await this.prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: hashToken(refreshToken),
        expiresAt: this.refreshExpiry(),
      },
    });

    return { accessToken, refreshToken };
  }

  /** RN-1.6: vencimiento deslizante, se renueva en cada rotación. */
  private refreshExpiry(): Date {
    const days = this.config.get<number>('REFRESH_TOKEN_TTL_DAYS') ?? 30;
    return new Date(this.clock.now().getTime() + days * DAY_MS);
  }

  /**
   * Cambia un refresh token válido por un par nuevo (CA-11, RN-1.6).
   * Si llega un token ya usado, se asume robo y se cierran todas las sesiones del usuario.
   */
  async rotate(refreshToken: string): Promise<AuthTokens & { user: User }> {
    const stored = await this.prisma.refreshToken.findUnique({
      where: { tokenHash: hashToken(refreshToken) },
      include: { user: true },
    });
    if (!stored) throw sessionExpired();

    if (stored.revokedAt) {
      await this.revokeAllForUser(stored.userId);
      throw sessionExpired();
    }
    if (stored.expiresAt <= this.clock.now()) throw sessionExpired();

    // Revocación condicional: si dos peticiones usan el mismo token a la vez, solo una gana.
    const { count } = await this.prisma.refreshToken.updateMany({
      where: { id: stored.id, revokedAt: null },
      data: { revokedAt: this.clock.now() },
    });
    if (count === 0) {
      await this.revokeAllForUser(stored.userId);
      throw sessionExpired();
    }

    return { ...(await this.issue(stored.user)), user: stored.user };
  }

  /** CA-15: idempotente; solo revoca tokens del propio usuario. */
  async revoke(refreshToken: string, userId: string): Promise<void> {
    await this.prisma.refreshToken.updateMany({
      where: { tokenHash: hashToken(refreshToken), userId, revokedAt: null },
      data: { revokedAt: this.clock.now() },
    });
  }

  private async revokeAllForUser(userId: string): Promise<void> {
    await this.prisma.refreshToken.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: this.clock.now() },
    });
  }
}
