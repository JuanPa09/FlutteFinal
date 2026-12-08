import { Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { effectiveTypeOf } from '../agents/agents.types.js';
import {
  catalogProductSelect,
  correctionSelect,
  toCatalogProductInput,
  toCorrectionInput,
} from '../agents/products/catalog.types.js';
import { effectiveCatalog } from '../agents/products/effective-catalog.js';
import { AgentCatalog, CatalogTools } from './catalog-tools.js';

/**
 * Herramientas de catálogo sobre la base (plan 007 §4.1). Cada consulta lee el catálogo
 * vigente en ese momento: una corrección del admin se ve en la consulta siguiente.
 */
@Injectable()
export class CatalogToolsService extends CatalogTools {
  constructor(prisma: PrismaService) {
    super((agentId) => loadCatalog(prisma, agentId));
  }
}

/** CA-5: null si el agente no existe, no tiene análisis o no es de Ventas. */
async function loadCatalog(
  prisma: PrismaService,
  agentId: string,
): Promise<AgentCatalog | null> {
  const agent = await prisma.agent.findUnique({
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
