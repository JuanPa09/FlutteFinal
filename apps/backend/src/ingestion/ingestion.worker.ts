import {
  Injectable,
  Logger,
  OnModuleDestroy,
  OnModuleInit,
} from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import {
  ExtractedContent,
  ExtractionError,
  SourceFailureCode,
} from './extraction/extraction.types.js';
import {
  SourceExtractor,
  SourceToExtract,
} from './extraction/source-extractor.js';
import { IngestionSettings } from './ingestion.settings.js';

interface ClaimedSource extends SourceToExtract {
  agentId: string;
}

/**
 * Worker de ingesta (ADR-0006). Postgres es la cola:
 * - reclama trabajo con `FOR UPDATE SKIP LOCKED` (varias instancias no se pisan);
 * - cada trabajo tiene un arrendamiento: si el proceso muere, otro lo retoma al vencer.
 *
 * En los tests el ciclo automático está apagado y se usa `runOnce()` / `runUntilIdle()`.
 */
@Injectable()
export class IngestionWorker implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(IngestionWorker.name);
  private timer?: NodeJS.Timeout;
  private active = 0;
  private stopped = false;

  constructor(
    private readonly prisma: PrismaService,
    private readonly extractor: SourceExtractor,
    private readonly settings: IngestionSettings,
  ) {}

  onModuleInit(): void {
    if (!this.settings.workerEnabled) return;
    this.timer = setInterval(() => this.kick(), this.settings.pollMs);
    this.timer.unref();
  }

  onModuleDestroy(): void {
    this.stopped = true;
    if (this.timer) clearInterval(this.timer);
  }

  /** Despierta al worker (al crear o reintentar una fuente) sin esperar al siguiente ciclo. */
  kick(): void {
    if (!this.settings.workerEnabled || this.stopped) return;
    while (this.active < this.settings.concurrency) {
      this.active++;
      void this.drain().finally(() => this.active--);
    }
  }

  /** Ejecuta un trabajo, si hay. Devuelve `true` si hizo algo. */
  async runOnce(): Promise<boolean> {
    return this.processNextSource();
  }

  /** Procesa hasta que no quede trabajo (tests y scripts). */
  async runUntilIdle(maxJobs = 100): Promise<number> {
    let done = 0;
    while (done < maxJobs && (await this.runOnce())) done++;
    return done;
  }

  private async drain(): Promise<void> {
    try {
      while (!this.stopped && (await this.runOnce())) {
        // sigue mientras haya trabajo
      }
    } catch (error) {
      this.logger.error('Error en el ciclo del worker', error as Error);
    }
  }

  // --- Fuentes (CA-1, CA-2, CA-7, CA-8) ---

  private async processNextSource(): Promise<boolean> {
    const source = await this.claimSource();
    if (!source) return false;

    try {
      const content = await this.extractor.extract(source);
      await this.completeSource(source, content);
    } catch (error) {
      const code: SourceFailureCode =
        error instanceof ExtractionError ? error.code : 'INTERNAL';
      if (code === 'INTERNAL')
        this.logger.error(`Fuente ${source.id}: ${(error as Error).message}`);
      await this.failSource(source, code);
    }
    return true;
  }

  /** Reclama la fuente pendiente más antigua (o una cuyo arrendamiento venció). */
  private async claimSource(): Promise<ClaimedSource | null> {
    const leaseSeconds = Math.round(this.settings.sourceLeaseMs / 1000);
    const rows = await this.prisma.$queryRaw<ClaimedSource[]>`
      UPDATE "sources"
      SET "status" = 'PROCESSING'::"SourceStatus",
          "lockedUntil" = now() + make_interval(secs => ${leaseSeconds}),
          "attempts" = "attempts" + 1
      WHERE "id" = (
        SELECT "id" FROM "sources"
        WHERE "status" = 'PENDING'::"SourceStatus"
           OR ("status" = 'PROCESSING'::"SourceStatus" AND "lockedUntil" < now())
        ORDER BY "createdAt"
        FOR UPDATE SKIP LOCKED
        LIMIT 1
      )
      RETURNING "id", "agentId", "type", "url", "storageKey", "mimeType"`;
    return rows[0] ?? null;
  }

  /**
   * Guarda el texto. CA-8: si con esta fuente se supera el máximo del agente, queda Con error.
   * Se bloquea la fila del agente para que dos fuentes que terminan a la vez no superen juntas el límite.
   */
  private async completeSource(
    source: ClaimedSource,
    content: ExtractedContent,
  ): Promise<void> {
    const chars = content.text.length;
    const stored = await this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "agents" WHERE "id" = ${source.agentId} FOR UPDATE`;
      const { _sum } = await tx.source.aggregate({
        where: {
          agentId: source.agentId,
          status: 'READY',
          id: { not: source.id },
        },
        _sum: { extractedChars: true },
      });
      if ((_sum.extractedChars ?? 0) + chars > this.settings.maxKnowledgeChars)
        return false;

      // Si la fuente se borró mientras se procesaba, no hay nada que actualizar (caso borde).
      await tx.source.updateMany({
        where: { id: source.id, status: 'PROCESSING' },
        data: {
          status: 'READY',
          extractedText: content.text,
          extractedChars: chars,
          pageCount: content.pageCount ?? null,
          failureCode: null,
          lockedUntil: null,
          processedAt: new Date(),
        },
      });
      return true;
    });

    if (!stored) {
      await this.failSource(source, 'KNOWLEDGE_LIMIT');
      return;
    }
    await this.requestAnalysis(source.agentId);
  }

  private async failSource(
    source: ClaimedSource,
    code: SourceFailureCode,
  ): Promise<void> {
    await this.prisma.source.updateMany({
      where: { id: source.id, status: 'PROCESSING' },
      data: {
        status: 'FAILED',
        failureCode: code,
        extractedText: null,
        extractedChars: null,
        lockedUntil: null,
        processedAt: new Date(),
      },
    });
    await this.requestAnalysis(source.agentId);
  }

  // --- Análisis del agente (la ejecución llega en la T7) ---

  /** Marca que el agente necesita un análisis nuevo (CA-16). Agrupa pedidos seguidos (debounce). */
  async requestAnalysis(agentId: string): Promise<void> {
    await this.prisma.agent.updateMany({
      where: { id: agentId },
      data: {
        analysisStatus: 'PENDING',
        analysisRequestedAt: new Date(),
        analysisFailureCode: null,
      },
    });
  }
}
