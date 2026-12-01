import { HttpStatus, Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { AppException } from '../core/errors/app-exception.js';
import { IngestionWorker } from '../ingestion/ingestion.worker.js';
import { AgentErrors } from './agent-errors.js';
import { AgentsService } from './agents.service.js';
import {
  AnalysisView,
  detailInclude,
  ProductView,
  toAnalysisView,
  toProductView,
} from './agents.types.js';

/**
 * Acciones de la spec 003 sobre un agente. Siempre se verifica primero que sea del admin
 * (CA-20 → 404 si es ajeno).
 */
@Injectable()
export class AgentIngestionService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly agents: AgentsService,
    private readonly worker: IngestionWorker,
  ) {}

  /** CA-11: catálogo completo de la instantánea vigente. */
  async catalog(
    ownerId: string,
    agentId: string,
  ): Promise<{ currency: string | null; products: ProductView[] }> {
    const agent = await this.agents.assertOwned(ownerId, agentId);
    if (!agent.currentAnalysisId)
      return { currency: agent.currencyOverride, products: [] };
    const analysis = await this.prisma.agentAnalysis.findUniqueOrThrow({
      where: { id: agent.currentAnalysisId },
      include: { products: { orderBy: { position: 'asc' } } },
    });
    return {
      currency: agent.currencyOverride ?? analysis.detectedCurrency,
      products: analysis.products.map(toProductView),
    };
  }

  /** CA-7: una fuente Con error vuelve a la cola. */
  async retrySource(
    ownerId: string,
    agentId: string,
    sourceId: string,
  ): Promise<void> {
    await this.agents.assertOwned(ownerId, agentId);
    const { count } = await this.prisma.source.updateMany({
      where: { id: sourceId, agentId, status: 'FAILED' },
      data: { status: 'PENDING', failureCode: null, lockedUntil: null },
    });
    if (count === 0) {
      const exists = await this.prisma.source.count({
        where: { id: sourceId, agentId },
      });
      if (!exists) throw AgentErrors.sourceNotFound();
      throw new AppException(
        'SOURCE_NOT_FAILED',
        'Solo se pueden reintentar fuentes con error',
        HttpStatus.CONFLICT,
      );
    }
    this.worker.kick();
  }

  /** CA-17: vuelve a leer todas las fuentes (las URLs se descargan de nuevo) y a analizar. */
  async reprocess(ownerId: string, agentId: string): Promise<void> {
    await this.agents.assertOwned(ownerId, agentId);
    await this.prisma.source.updateMany({
      where: { agentId },
      data: {
        status: 'PENDING',
        failureCode: null,
        extractedText: null,
        extractedChars: null,
        pageCount: null,
        lockedUntil: null,
      },
    });
    // La instantánea vigente se conserva y se muestra "Actualizando…" (CA-16).
    await this.worker.requestAnalysis(agentId);
    this.worker.kick();
  }

  /** CA-19 */
  async retryAnalysis(ownerId: string, agentId: string): Promise<void> {
    const agent = await this.agents.assertOwned(ownerId, agentId);
    if (agent.analysisStatus !== 'FAILED') {
      throw new AppException(
        'ANALYSIS_NOT_FAILED',
        'Solo se puede reintentar un análisis con error',
        HttpStatus.CONFLICT,
      );
    }
    await this.worker.requestAnalysis(agentId);
    this.worker.kick();
  }

  /** CA-12 / CA-13 (RN-0.1: solo se puede bajar de Ventas a Informativo). */
  async setType(
    ownerId: string,
    agentId: string,
    type: 'INFORMATIVE' | 'SUGGESTED',
  ): Promise<AnalysisView> {
    await this.agents.assertOwned(ownerId, agentId);
    await this.prisma.agent.update({
      where: { id: agentId },
      data: { typeOverride: type === 'INFORMATIVE' ? 'INFORMATIVE' : null },
    });
    return this.analysisView(agentId);
  }

  /** CA-21 */
  async setCurrency(
    ownerId: string,
    agentId: string,
    currency: string,
  ): Promise<AnalysisView> {
    await this.agents.assertOwned(ownerId, agentId);
    await this.prisma.agent.update({
      where: { id: agentId },
      data: { currencyOverride: currency },
    });
    return this.analysisView(agentId);
  }

  private async analysisView(agentId: string): Promise<AnalysisView> {
    const agent = await this.prisma.agent.findUniqueOrThrow({
      where: { id: agentId },
      include: detailInclude,
    });
    return toAnalysisView(agent);
  }
}
