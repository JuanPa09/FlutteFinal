import { Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { loadAgentCatalog } from '../agents/products/agent-catalog.js';
import { CatalogTools } from './catalog-tools.js';

/**
 * Herramientas de catálogo sobre la base (plan 007 §4.1). Cada consulta lee el catálogo
 * vigente en ese momento: una corrección del admin se ve en la consulta siguiente.
 */
@Injectable()
export class CatalogToolsService extends CatalogTools {
  constructor(prisma: PrismaService) {
    super((agentId) => loadAgentCatalog(prisma, agentId));
  }
}
