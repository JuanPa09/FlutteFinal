import { HttpStatus, Injectable } from '@nestjs/common';
import { Prisma } from '../generated/prisma/client.js';
import { AppException } from '../core/errors/app-exception.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import {
  CATALOG_PAGE_SIZE,
  containsPattern,
  decodeCursor,
  encodeCursor,
} from './catalog-query.js';
import {
  CatalogAgent,
  catalogInclude,
  CatalogPage,
  toCatalogAgent,
  toCatalogCard,
} from './catalog.types.js';
import type { SearchCatalogDto } from './dto/search-catalog.dto.js';

export const CatalogErrors = {
  /** CA-11: igual si no existe, si es un Borrador o si se eliminó. */
  notAvailable: () =>
    new AppException(
      'NOT_FOUND',
      'Este agente no está disponible por ahora',
      HttpStatus.NOT_FOUND,
    ),
  invalidCursor: () =>
    new AppException(
      'VALIDATION_ERROR',
      'Hay campos con errores',
      HttpStatus.BAD_REQUEST,
      { fields: { cursor: ['El cursor no es válido'] } },
    ),
};

/** Explorar y ficha del consumidor (spec 005, CA-1 a CA-11). Solo agentes Publicados. */
@Injectable()
export class CatalogService {
  constructor(private readonly prisma: PrismaService) {}

  /** CA-1 a CA-8, RN-5.1 a RN-5.3 */
  async browse(
    consumerId: string,
    dto: SearchCatalogDto,
  ): Promise<CatalogPage> {
    const cursor = dto.cursor ? decodeCursor(dto.cursor) : null;
    if (dto.cursor && !cursor) throw CatalogErrors.invalidCursor();

    const conditions: Prisma.Sql[] = [
      Prisma.sql`a."status" = 'PUBLISHED'::"AgentStatus"`,
    ];
    if (dto.q) {
      const pattern = containsPattern(dto.q);
      // RN-5.3: sin mayúsculas ni tildes, en el nombre, la descripción y el negocio.
      conditions.push(Prisma.sql`(
        unaccent(lower(a."name")) LIKE unaccent(${pattern}) ESCAPE '\\'
        OR unaccent(lower(coalesce(a."description", ''))) LIKE unaccent(${pattern}) ESCAPE '\\'
        OR unaccent(lower(coalesce(u."businessName", ''))) LIKE unaccent(${pattern}) ESCAPE '\\'
      )`);
    }
    if (dto.takesOrders) {
      // Mismo criterio que effectiveTypeOf: Ventas sugerido y sin anulación a Informativo.
      conditions.push(Prisma.sql`(
        an."suggestedType" = 'SALES'::"AgentType"
        AND a."typeOverride" IS DISTINCT FROM 'INFORMATIVE'::"AgentType"
      )`);
    }
    if (cursor) {
      conditions.push(
        Prisma.sql`(a."publishedAt", a."id") < (${cursor.publishedAt}, ${cursor.id})`,
      );
    }

    // RN-5.2: publicados más recientemente primero; el id desempata (orden estable).
    const rows = await this.prisma.$queryRaw<
      { id: string; publishedAt: Date }[]
    >`
      SELECT a."id", a."publishedAt"
      FROM "agents" a
      JOIN "users" u ON u."id" = a."ownerId"
      LEFT JOIN "agent_analyses" an ON an."id" = a."currentAnalysisId"
      WHERE ${Prisma.join(conditions, ' AND ')}
      ORDER BY a."publishedAt" DESC, a."id" DESC
      LIMIT ${CATALOG_PAGE_SIZE + 1}`;

    const page = rows.slice(0, CATALOG_PAGE_SIZE);
    const agents = await this.prisma.agent.findMany({
      where: { id: { in: page.map((r) => r.id) } },
      include: catalogInclude(consumerId),
    });
    const byId = new Map(agents.map((a) => [a.id, a]));
    const last = page.at(-1);
    return {
      items: page
        .map((r) => byId.get(r.id))
        .filter((a) => a !== undefined)
        .map(toCatalogCard),
      nextCursor:
        rows.length > CATALOG_PAGE_SIZE && last
          ? encodeCursor({ publishedAt: last.publishedAt, id: last.id })
          : null,
    };
  }

  /** CA-9 a CA-11 */
  async get(consumerId: string, id: string): Promise<CatalogAgent> {
    const agent = await this.prisma.agent.findFirst({
      where: { id, status: 'PUBLISHED' },
      include: catalogInclude(consumerId),
    });
    if (!agent) throw CatalogErrors.notAvailable();
    return toCatalogAgent(agent);
  }
}
