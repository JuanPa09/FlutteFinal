import { Injectable } from '@nestjs/common';
import type { Agent, Prisma } from '../../generated/prisma/client.js';
import { PrismaService } from '../../core/prisma/prisma.service.js';
import { AgentsService } from '../agents.service.js';
import { effectiveTypeOf } from '../agents.types.js';
import {
  CatalogErrors,
  catalogProductSelect,
  CatalogView,
  correctionSelect,
  toCatalogProductInput,
  toCorrectionInput,
} from './catalog.types.js';
import { UpdateCatalogItemDto } from './dto/catalog.dto.js';
import { effectiveCatalog } from './effective-catalog.js';

type Db = PrismaService | Prisma.TransactionClient;

/** Spec 011: el catálogo vigente del admin y sus correcciones. Solo el dueño (CA-18). */
@Injectable()
export class CatalogService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly agents: AgentsService,
  ) {}

  /** CA-1, CA-2, CA-7, CA-9, CA-13, CA-14 */
  async catalog(ownerId: string, agentId: string): Promise<CatalogView> {
    const agent = await this.agents.assertOwned(ownerId, agentId);
    return (await this.load(this.prisma, agent)).view;
  }

  /**
   * CA-3 a CA-5, CA-8, CA-10, CA-11, CA-13, CA-14. Bloquea el agente para que dos retiros a la
   * vez no dejen el catálogo vacío (RN-11.5). Gana el último cambio guardado.
   */
  async update(
    ownerId: string,
    agentId: string,
    dto: UpdateCatalogItemDto,
  ): Promise<CatalogView> {
    if (dto.price === undefined && dto.withdrawn === undefined) {
      throw CatalogErrors.nothingToChange();
    }
    await this.agents.assertOwned(ownerId, agentId);

    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM agents WHERE id = ${agentId} FOR UPDATE`;
      const agent = await tx.agent.findUniqueOrThrow({
        where: { id: agentId },
      });
      const { view, salesAgent } = await this.load(tx, agent);
      const item = view.items.find((i) => i.key === dto.key);
      const waiting = view.waiting.find((w) => w.key === dto.key);
      if (!item && !waiting) throw CatalogErrors.productNotFound();

      if (!item && (dto.price || dto.withdrawn === true)) {
        throw CatalogErrors.notInDocument();
      }
      if (
        item &&
        dto.withdrawn === true &&
        !item.withdrawn &&
        salesAgent &&
        view.summary.offered <= 1
      ) {
        throw CatalogErrors.lastProduct();
      }

      const where = {
        agentId_nameKey: { agentId, nameKey: dto.key },
      };
      const existing = await tx.productCorrection.findUnique({ where });
      const price =
        dto.price === undefined
          ? (existing?.price?.toFixed(2) ?? null)
          : dto.price;
      const withdrawn = dto.withdrawn ?? existing?.withdrawn ?? false;
      const documentPrices =
        dto.price && item
          ? item.documentPrices
          : (existing?.documentPrices ?? []);

      if (price === null && !withdrawn) {
        // Invariante del plan §3: sin precio ni retiro, la fila no existe.
        if (existing) await tx.productCorrection.delete({ where });
      } else {
        const data = {
          name: item?.name ?? existing!.name,
          price,
          documentPrices,
          withdrawn,
        };
        await tx.productCorrection.upsert({
          where,
          create: { agentId, nameKey: dto.key, ...data },
          update: data,
        });
      }
      return (await this.load(tx, agent)).view;
    });
  }

  private async load(db: Db, agent: Agent) {
    const [analysis, corrections] = await Promise.all([
      agent.currentAnalysisId
        ? db.agentAnalysis.findUnique({
            where: { id: agent.currentAnalysisId },
            select: {
              suggestedType: true,
              detectedCurrency: true,
              products: {
                select: catalogProductSelect,
                orderBy: { position: 'asc' },
              },
            },
          })
        : null,
      db.productCorrection.findMany({
        where: { agentId: agent.id },
        select: correctionSelect,
        orderBy: { createdAt: 'asc' },
      }),
    ]);
    const catalog = effectiveCatalog(
      analysis?.products.map(toCatalogProductInput) ?? [],
      corrections.map(toCorrectionInput),
    );
    const view: CatalogView = {
      currency: agent.currencyOverride ?? analysis?.detectedCurrency ?? null,
      ...catalog,
    };
    const salesAgent =
      effectiveTypeOf(analysis?.suggestedType, agent.typeOverride) === 'SALES';
    return { view, salesAgent };
  }
}
