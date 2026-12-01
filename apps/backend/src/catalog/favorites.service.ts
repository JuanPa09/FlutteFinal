import { Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { CatalogErrors } from './catalog.service.js';
import { FavoriteItem, toFavoriteItem } from './catalog.types.js';

/** Favoritos del consumidor (spec 005, CA-12 a CA-16, RN-5.4). */
@Injectable()
export class FavoritesService {
  constructor(private readonly prisma: PrismaService) {}

  /** CA-13, CA-14: del más reciente al más antiguo; los despublicados quedan, no disponibles. */
  async list(consumerId: string): Promise<FavoriteItem[]> {
    const favorites = await this.prisma.favorite.findMany({
      where: { consumerId },
      orderBy: [{ createdAt: 'desc' }, { agentId: 'desc' }],
      include: {
        agent: {
          include: {
            owner: { select: { businessName: true } },
            currentAnalysis: { select: { suggestedType: true } },
          },
        },
      },
    });
    return favorites.map((f) => toFavoriteItem(f.agent));
  }

  /**
   * CA-12: idempotente. Solo se puede marcar un agente Publicado; si ya era favorito,
   * no cambia nada aunque luego se haya despublicado (caso borde de la spec).
   */
  async add(consumerId: string, agentId: string): Promise<void> {
    const inserted = await this.prisma.$executeRaw`
      INSERT INTO "favorites" ("consumerId", "agentId")
      SELECT ${consumerId}, a."id" FROM "agents" a
      WHERE a."id" = ${agentId} AND a."status" = 'PUBLISHED'::"AgentStatus"
      ON CONFLICT DO NOTHING`;
    if (inserted > 0) return;
    const existing = await this.prisma.favorite.count({
      where: { consumerId, agentId },
    });
    if (existing === 0) throw CatalogErrors.notAvailable();
  }

  /** CA-12, CA-14: idempotente; también para agentes despublicados. */
  async remove(consumerId: string, agentId: string): Promise<void> {
    await this.prisma.favorite.deleteMany({ where: { consumerId, agentId } });
  }
}
