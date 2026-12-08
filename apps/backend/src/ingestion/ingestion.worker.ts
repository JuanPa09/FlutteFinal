import {
  Injectable,
  Logger,
  OnModuleDestroy,
  OnModuleInit,
} from '@nestjs/common';
import { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import {
  AnalysisPostprocessor,
  ProcessedAnalysis,
} from './analysis/analysis.postprocessor.js';
import {
  AnalysisFailureCode,
  KnowledgeModel,
  KnowledgeModelError,
  ModelUsage,
} from './analysis/knowledge-model.js';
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

interface ClaimedAnalysis {
  id: string;
  analysisAttempts: number;
  /** Pedido que atiende este análisis: si cambia mientras corre, hay que repetirlo (CA-16). */
  analysisRequestVersion: number;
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
    private readonly model: KnowledgeModel,
    private readonly postprocessor: AnalysisPostprocessor,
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

  /** Ejecuta un trabajo, si hay. Las fuentes van antes que los análisis. Devuelve `true` si hizo algo. */
  async runOnce(): Promise<boolean> {
    return (
      (await this.processNextSource()) || (await this.processNextAnalysis())
    );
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

  // --- Análisis del agente (CA-9, CA-16, CA-18, CA-19) ---

  /**
   * Marca que el agente necesita un análisis nuevo (CA-16). Pedidos seguidos se agrupan (debounce).
   * Si ya hay un análisis en curso NO se le quita el estado RUNNING (evita dos análisis en paralelo):
   * solo se actualiza la fecha del pedido, y el análisis en curso se repetirá al terminar.
   */
  async requestAnalysis(agentId: string): Promise<void> {
    await this.prisma.$executeRaw`
      UPDATE "agents"
      SET "analysisRequestedAt" = now(),
          "analysisRequestVersion" = "analysisRequestVersion" + 1,
          "analysisAttempts" = 0,
          "analysisFailureCode" = NULL,
          "analysisStatus" = CASE WHEN "analysisStatus" = 'RUNNING'::"AnalysisStatus"
                                  THEN 'RUNNING'::"AnalysisStatus"
                                  ELSE 'PENDING'::"AnalysisStatus" END
      WHERE "id" = ${agentId}`;
  }

  private async processNextAnalysis(): Promise<boolean> {
    const claimed = await this.claimAnalysis();
    if (!claimed) return false;

    try {
      const result = await this.analyze(claimed.id);
      if (result) await this.saveSnapshot(claimed.id, result);
      else await this.clearSnapshot(claimed.id); // CA-18: no hay fuentes listas
      await this.finishAnalysis(claimed);
    } catch (error) {
      await this.failAnalysis(claimed, error);
    }
    return true;
  }

  /**
   * Reclama un agente que necesita análisis: pedido hace más que el debounce (agrupa tandas),
   * o con arrendamiento vencido, y SIN fuentes pendientes ni en proceso (se analiza una vez por tanda).
   */
  private async claimAnalysis(): Promise<ClaimedAnalysis | null> {
    const leaseSeconds = Math.round(this.settings.analysisLeaseMs / 1000);
    const debounceSeconds = this.settings.analysisDebounceMs / 1000;
    const rows = await this.prisma.$queryRaw<ClaimedAnalysis[]>`
      UPDATE "agents"
      SET "analysisStatus" = 'RUNNING'::"AnalysisStatus",
          "analysisStartedAt" = now(),
          "analysisLockedUntil" = now() + make_interval(secs => ${leaseSeconds}),
          "analysisAttempts" = "analysisAttempts" + 1
      WHERE "id" = (
        SELECT a."id" FROM "agents" a
        WHERE (
            (a."analysisStatus" = 'PENDING'::"AnalysisStatus"
              AND a."analysisRequestedAt" <= now() - make_interval(secs => ${debounceSeconds}))
            OR (a."analysisStatus" = 'RUNNING'::"AnalysisStatus" AND a."analysisLockedUntil" < now())
          )
          AND NOT EXISTS (
            SELECT 1 FROM "sources" s
            WHERE s."agentId" = a."id"
              AND s."status" IN ('PENDING'::"SourceStatus", 'PROCESSING'::"SourceStatus")
          )
        ORDER BY a."analysisRequestedAt"
        FOR UPDATE SKIP LOCKED
        LIMIT 1
      )
      RETURNING "id", "analysisAttempts", "analysisRequestVersion"`;
    return rows[0] ?? null;
  }

  /** Lee todas las fuentes listas y las analiza. `null` si no hay ninguna. */
  private async analyze(agentId: string): Promise<SnapshotData | null> {
    const sources = await this.prisma.source.findMany({
      where: { agentId, status: 'READY' },
      orderBy: { createdAt: 'asc' },
      select: { id: true, fileName: true, url: true, extractedText: true },
    });
    const documents = sources
      .filter((s) => s.extractedText)
      .map((s) => ({
        id: s.id,
        title: s.fileName ?? s.url ?? 'Fuente',
        text: s.extractedText!,
      }));
    if (documents.length === 0) return null;

    const { analysis, usage } = await this.model.analyze(documents);
    const processed = await this.postprocessor.process(analysis);
    const knowledge = documents
      .map((d) => `## ${d.title}\n\n${d.text}`)
      .join('\n\n');
    return {
      processed,
      usage,
      knowledge,
      sourceIds: documents.map((d) => d.id),
    };
  }

  /** Guarda la instantánea nueva y la vuelve la vigente (RN-3.9: la anterior sirvió hasta ahora). */
  private async saveSnapshot(
    agentId: string,
    data: SnapshotData,
  ): Promise<void> {
    const { processed, usage } = data;
    try {
      await this.prisma.$transaction(async (tx) => {
        const snapshot = await tx.agentAnalysis.create({
          data: {
            agentId,
            summary: processed.summary,
            suggestedType: processed.suggestedType,
            detectedCurrency: processed.detectedCurrency,
            knowledge: data.knowledge,
            knowledgeChars: data.knowledge.length,
            sourceIds: data.sourceIds,
            model: usage.model,
            inputTokens: usage.inputTokens,
            outputTokens: usage.outputTokens,
            products: { create: processed.products },
            mcpServers: { create: processed.mcpServers },
          },
        });
        await tx.agent.update({
          where: { id: agentId },
          data: { currentAnalysisId: snapshot.id },
        });
        await tx.agentAnalysis.deleteMany({
          where: { agentId, id: { not: snapshot.id } },
        });
      });
    } catch (error) {
      if (isGone(error)) return; // el agente se eliminó mientras se analizaba
      throw error;
    }
  }

  /**
   * CA-18 de la 003: sin fuentes listas se borra el análisis. Spec 004, RN-4.8: un agente
   * Publicado conserva su último conocimiento válido (la app muestra "Necesita atención").
   * La fila se bloquea para no cruzarse con una publicación o despublicación.
   */
  private async clearSnapshot(agentId: string): Promise<void> {
    await this.prisma.$transaction(async (tx) => {
      const rows = await tx.$queryRaw<{ status: string }[]>`
        SELECT "status" FROM "agents" WHERE "id" = ${agentId} FOR UPDATE`;
      if (rows.length === 0 || rows[0].status === 'PUBLISHED') return;
      await tx.agent.update({
        where: { id: agentId },
        data: { currentAnalysisId: null },
      });
      await tx.agentAnalysis.deleteMany({ where: { agentId } });
    });
  }

  /** Si llegó un pedido nuevo mientras corría (cambiaron las fuentes), se repite; si no, queda al día. */
  private async finishAnalysis(claimed: ClaimedAnalysis): Promise<void> {
    const upToDate = await this.prisma.agent.updateMany({
      where: {
        id: claimed.id,
        analysisRequestVersion: claimed.analysisRequestVersion,
      },
      data: {
        analysisStatus: null,
        analysisLockedUntil: null,
        analysisAttempts: 0,
        analysisFailureCode: null,
      },
    });
    if (upToDate.count === 0) {
      await this.prisma.agent.updateMany({
        where: { id: claimed.id },
        data: { analysisStatus: 'PENDING', analysisLockedUntil: null },
      });
    }
  }

  /**
   * CA-19: el análisis anterior se conserva. Fallos transitorios de la IA → reintento con espera
   * creciente; al agotarse, o con fallos definitivos → FAILED con su código.
   */
  private async failAnalysis(
    claimed: ClaimedAnalysis,
    error: unknown,
  ): Promise<void> {
    const modelError = error instanceof KnowledgeModelError ? error : null;
    const code: AnalysisFailureCode = modelError?.code ?? 'ANALYSIS_ERROR';
    if (!modelError)
      this.logger.error(`Análisis del agente ${claimed.id}`, error as Error);

    const backoff =
      this.settings.analysisBackoffMs[claimed.analysisAttempts - 1];
    const retry = modelError?.retryable === true && backoff !== undefined;
    const version = claimed.analysisRequestVersion;

    // Cada escritura exige que no haya llegado otro pedido mientras corría (CA-16): la
    // condición y el cambio van en la misma sentencia, sin ventana entre leer y escribir.
    if (retry) {
      // El reintento se programa con el reloj de Postgres, el mismo con el que se reclama
      // (claimAnalysis): mezclar el de Node con el de la base hacía que un reintento sin
      // espera (tests) pudiera quedar "en el futuro" por unos milisegundos.
      const backoffSeconds = backoff / 1000;
      const scheduled = await this.prisma.$executeRaw`
        UPDATE "agents"
        SET "analysisStatus" = 'PENDING'::"AnalysisStatus",
            "analysisLockedUntil" = NULL,
            "analysisRequestedAt" = now() + make_interval(secs => ${backoffSeconds})
        WHERE "id" = ${claimed.id} AND "analysisRequestVersion" = ${version}`;
      if (scheduled > 0) return;
    } else {
      const failed = await this.prisma.agent.updateMany({
        where: { id: claimed.id, analysisRequestVersion: version },
        data: {
          analysisStatus: 'FAILED',
          analysisLockedUntil: null,
          analysisFailureCode: code,
        },
      });
      if (failed.count > 0) return;
    }
    // Llegó un pedido nuevo mientras corría: se atiende ese, sin esperar ni marcar el fallo.
    await this.prisma.agent.updateMany({
      where: { id: claimed.id },
      data: { analysisStatus: 'PENDING', analysisLockedUntil: null },
    });
  }
}

interface SnapshotData {
  processed: ProcessedAnalysis;
  usage: ModelUsage;
  knowledge: string;
  sourceIds: string[];
}

/** El agente ya no existe (FK o registro faltante). */
function isGone(error: unknown): boolean {
  return (
    error instanceof Prisma.PrismaClientKnownRequestError &&
    (error.code === 'P2003' || error.code === 'P2025')
  );
}
