import { Injectable, Logger, OnApplicationBootstrap } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';

/**
 * ADR-0008: el `ReplyHub` vive en memoria. Si el servidor se cayó con respuestas en curso,
 * al arrancar se marcan como fallidas para que el consumidor pueda reintentarlas (CA-7).
 */
@Injectable()
export class ChatRecovery implements OnApplicationBootstrap {
  private readonly logger = new Logger(ChatRecovery.name);

  constructor(private readonly prisma: PrismaService) {}

  async onApplicationBootstrap(): Promise<void> {
    const { count } = await this.prisma.chatMessage.updateMany({
      where: { status: 'STREAMING' },
      data: {
        status: 'FAILED',
        failureCode: 'AI_INTERRUPTED',
        text: '',
        completedAt: new Date(),
      },
    });
    if (count > 0) {
      this.logger.warn(
        `${count} respuestas interrumpidas marcadas como fallidas`,
      );
    }
  }
}
