import { randomUUID } from 'node:crypto';
import { Injectable, Logger } from '@nestjs/common';
import { Prisma, Source } from '../generated/prisma/client.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { FileStorage } from '../core/storage/file-storage.js';
import {
  InvalidUrlError,
  normalizeUrl,
} from '../core/security/url-normalizer.js';
import { UrlSafetyPolicy } from '../core/security/url-safety-policy.js';
import { AppException } from '../core/errors/app-exception.js';
import { AgentErrors } from './agent-errors.js';
import { AgentLimits } from './agent-limits.js';
import { IngestionWorker } from '../ingestion/ingestion.worker.js';
import { AgentsService } from './agents.service.js';
import { inspectFile } from './file-inspector.js';
import { SourceView, toSourceView } from './agents.types.js';

const isUniqueViolation = (error: unknown) =>
  error instanceof Prisma.PrismaClientKnownRequestError &&
  error.code === 'P2002';

type Tx = Prisma.TransactionClient;

export interface UploadedFileData {
  originalname: string;
  size: number;
  buffer: Buffer;
}

/** Fuentes de un agente (spec 002). Siempre se verifica primero que el agente sea del admin. */
@Injectable()
export class SourcesService {
  private readonly logger = new Logger(SourcesService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly agents: AgentsService,
    private readonly limits: AgentLimits,
    private readonly urlPolicy: UrlSafetyPolicy,
    private readonly storage: FileStorage,
    private readonly worker: IngestionWorker,
  ) {}

  /** CA-11 a CA-14, CA-21. El tamaño (CA-13) lo corta multer antes de llegar aquí. */
  async addFile(
    ownerId: string,
    agentId: string,
    file: UploadedFileData,
  ): Promise<SourceView> {
    await this.agents.assertOwned(ownerId, agentId);

    const inspection = inspectFile(file.originalname, file.buffer);
    if (!inspection.ok) {
      throw {
        UNSUPPORTED_FILE_TYPE: AgentErrors.unsupportedFile,
        FILE_CONTENT_MISMATCH: AgentErrors.contentMismatch,
        EMPTY_FILE: AgentErrors.emptyFile,
      }[inspection.error]();
    }

    // Se escribe primero el archivo y luego la fila; si la fila falla, se borra el archivo.
    const sourceId = randomUUID();
    const storageKey = `agents/${agentId}/${sourceId}`;
    await this.storage.save(storageKey, file.buffer);
    try {
      const source = await this.createWithinLimit(agentId, (tx) =>
        tx.source.create({
          data: {
            id: sourceId,
            agentId,
            type: 'FILE',
            fileName: inspection.displayName,
            mimeType: inspection.mimeType,
            sizeBytes: file.size,
            storageKey,
          },
        }),
      );
      this.worker.kick(); // spec 003, CA-1: se procesa sola
      return toSourceView(source);
    } catch (error) {
      await this.storage.delete(storageKey).catch(() => undefined);
      throw error;
    }
  }

  /** CA-20, CA-22, RN-2.8 */
  async remove(
    ownerId: string,
    agentId: string,
    sourceId: string,
  ): Promise<void> {
    const source = await this.prisma.$transaction(async (tx) => {
      // Fila del agente bloqueada: dos borrados simultáneos no pueden dejar a un Publicado
      // sin fuentes Listas, y un borrado no se cruza con una publicación (plan 004 §5.1).
      const agent = await this.agents
        .lockOwned(tx, ownerId, agentId)
        .catch((error: unknown) => {
          throw error instanceof AppException
            ? AgentErrors.sourceNotFound()
            : error;
        });
      const found = await tx.source.findFirst({
        where: { id: sourceId, agentId },
      });
      if (!found) throw AgentErrors.sourceNotFound();

      // Spec 004, CA-20
      if (agent.status === 'PUBLISHED' && found.status === 'READY') {
        const ready = await tx.source.count({
          where: { agentId, status: 'READY' },
        });
        if (ready <= 1) throw AgentErrors.lastReadySource();
      }

      await tx.source.delete({ where: { id: found.id } });
      await tx.agent.update({
        where: { id: agentId },
        data: { updatedAt: new Date() },
      });
      return found;
    });
    // Spec 003, CA-16: cambió la documentación → se vuelve a analizar el agente.
    await this.worker.requestAnalysis(agentId);
    this.worker.kick();
    if (source.storageKey) {
      await this.storage.delete(source.storageKey).catch((error: unknown) => {
        this.logger.error(
          `No se pudo borrar el archivo ${source.storageKey}`,
          error,
        );
      });
    }
  }

  /** CA-16, CA-17, CA-18, CA-21 */
  async addUrl(
    ownerId: string,
    agentId: string,
    rawUrl: string,
  ): Promise<SourceView> {
    await this.agents.assertOwned(ownerId, agentId);

    let url: string;
    try {
      url = normalizeUrl(rawUrl);
    } catch (error) {
      if (error instanceof InvalidUrlError) throw AgentErrors.invalidUrl();
      throw error;
    }
    if (!(await this.urlPolicy.check(url)).allowed)
      throw AgentErrors.urlNotAllowed();

    try {
      const source = await this.createWithinLimit(agentId, (tx) =>
        tx.source.create({ data: { agentId, type: 'URL', url } }),
      );
      this.worker.kick(); // spec 003, CA-1: se procesa sola
      return toSourceView(source);
    } catch (error) {
      if (isUniqueViolation(error)) throw AgentErrors.urlAlreadyAdded();
      throw error;
    }
  }

  /**
   * Crea la fuente respetando el límite (RN-2.6) y actualiza `updatedAt` del agente (CA-2),
   * todo en una transacción.
   */
  async createWithinLimit(
    agentId: string,
    create: (tx: Tx) => Promise<Source>,
  ): Promise<Source> {
    return this.prisma.$transaction(async (tx) => {
      const count = await tx.source.count({ where: { agentId } });
      if (count >= this.limits.maxSourcesPerAgent) {
        throw AgentErrors.sourceLimit(this.limits.maxSourcesPerAgent);
      }
      const source = await create(tx);
      await tx.agent.update({
        where: { id: agentId },
        data: { updatedAt: new Date() },
      });
      return source;
    });
  }
}
