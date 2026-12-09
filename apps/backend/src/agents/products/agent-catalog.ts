import type { PrismaService } from '../../core/prisma/prisma.service.js';
import type { Prisma } from '../../generated/prisma/client.js';
import { effectiveTypeOf } from '../agents.types.js';
import {
  catalogProductSelect,
  correctionSelect,
  toCatalogProductInput,
  toCorrectionInput,
} from './catalog.types.js';
import { CatalogItem, effectiveCatalog } from './effective-catalog.js';

/** El catálogo vigente de un agente de Ventas (spec 011), como lo ven las specs 007 y 008. */
export interface AgentCatalog {
  currency: string | null;
  items: CatalogItem[];
}

type Db = PrismaService | Prisma.TransactionClient;

/** null si el agente no existe, no tiene análisis o no es de Ventas (007, CA-5; 008, CA-19). */
export async function loadAgentCatalog(
  db: Db,
  agentId: string,
): Promise<AgentCatalog | null> {
  const agent = await db.agent.findUnique({
    where: { id: agentId },
    select: {
      typeOverride: true,
      currencyOverride: true,
      currentAnalysis: {
        select: {
          suggestedType: true,
          detectedCurrency: true,
          products: {
            select: catalogProductSelect,
            orderBy: { position: 'asc' },
          },
        },
      },
      productCorrections: { select: correctionSelect },
    },
  });
  const analysis = agent?.currentAnalysis;
  if (!agent || !analysis) return null;
  if (effectiveTypeOf(analysis.suggestedType, agent.typeOverride) !== 'SALES')
    return null;
  const { items } = effectiveCatalog(
    analysis.products.map(toCatalogProductInput),
    agent.productCorrections.map(toCorrectionInput),
  );
  return {
    currency: agent.currencyOverride ?? analysis.detectedCurrency,
    items,
  };
}
