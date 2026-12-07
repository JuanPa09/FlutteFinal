import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../core/prisma/prisma.service.js';
import type { Prisma } from '../generated/prisma/client.js';

/** Un mensaje reservado del día; `day` es 'AAAA-MM-DD' en CHAT_DAY_TIMEZONE. */
export interface UsageReservation {
  userId: string;
  day: string;
}

/**
 * Límite diario de mensajes (RN-6.4, CA-24). Se reserva al empezar una respuesta y se libera
 * si falla: así solo cuentan las respuestas completas o detenidas, sin carreras entre
 * dispositivos.
 */
@Injectable()
export class ChatUsageService {
  private readonly limit: number;
  private readonly timeZone: string;

  constructor(
    private readonly prisma: PrismaService,
    config: ConfigService,
  ) {
    this.limit = Number(config.get('CHAT_DAILY_LIMIT') ?? 50);
    this.timeZone =
      config.get<string>('CHAT_DAY_TIMEZONE') ?? 'America/Guatemala';
  }

  /** null = ya llegó al límite de hoy. Acepta una transacción para deshacerse con ella. */
  async reserve(
    userId: string,
    db: Pick<Prisma.TransactionClient, '$queryRaw'> = this.prisma,
  ): Promise<UsageReservation | null> {
    const rows = await db.$queryRaw<{ day: string }[]>`
      INSERT INTO chat_usage ("userId", day, count)
      VALUES (${userId}, (now() AT TIME ZONE ${this.timeZone})::date, 1)
      ON CONFLICT ("userId", day)
        DO UPDATE SET count = chat_usage.count + 1
        WHERE chat_usage.count < ${this.limit}
      RETURNING day::text AS day`;
    return rows.length > 0 ? { userId, day: rows[0].day } : null;
  }

  /** Devuelve el mensaje reservado (la respuesta falló). */
  async release(reservation: UsageReservation): Promise<void> {
    await this.prisma.$executeRaw`
      UPDATE chat_usage SET count = GREATEST(count - 1, 0)
      WHERE "userId" = ${reservation.userId} AND day = ${reservation.day}::date`;
  }

  /** Mensajes usados hoy (para pruebas y diagnóstico). */
  async usedToday(userId: string): Promise<number> {
    const rows = await this.prisma.$queryRaw<{ count: number }[]>`
      SELECT count FROM chat_usage
      WHERE "userId" = ${userId} AND day = (now() AT TIME ZONE ${this.timeZone})::date`;
    return rows[0]?.count ?? 0;
  }
}
