import { Injectable, Logger } from '@nestjs/common';
import { AgentStatus, Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { FileStorage } from '../core/storage/file-storage.js';
import { IngestionWorker } from '../ingestion/ingestion.worker.js';
import { AgentErrors } from './agent-errors.js';
import { AgentLimits } from './agent-limits.js';
import {
  AgentDetail,
  AgentSummary,
  detailInclude,
  nameKeyOf,
  summaryInclude,
  toDetail,
  toSummary,
} from './agents.types.js';
import { UpdateAgentConfigDto } from './dto/agent-config.dto.js';
import { CreateAgentDto, UpdateAgentDto } from './dto/agent.dto.js';

const isUniqueViolation = (error: unknown) =>
  error instanceof Prisma.PrismaClientKnownRequestError &&
  error.code === 'P2002';

/** CRUD de agentes. Toda consulta va filtrada por `ownerId` (CA-22). */
@Injectable()
export class AgentsService {
  private readonly logger = new Logger(AgentsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly storage: FileStorage,
    private readonly limits: AgentLimits,
    private readonly worker: IngestionWorker,
  ) {}

  /** CA-1, CA-2 */
  async list(ownerId: string): Promise<AgentSummary[]> {
    const agents = await this.prisma.agent.findMany({
      where: { ownerId },
      orderBy: { updatedAt: 'desc' },
      include: summaryInclude,
    });
    return agents.map(toSummary);
  }

  /** CA-5, CA-6, CA-7, CA-10 */
  async create(ownerId: string, dto: CreateAgentDto): Promise<AgentDetail> {
    try {
      const agent = await this.prisma.$transaction(async (tx) => {
        const count = await tx.agent.count({ where: { ownerId } });
        if (count >= this.limits.maxAgentsPerAdmin) {
          throw AgentErrors.agentLimit(this.limits.maxAgentsPerAdmin);
        }
        return tx.agent.create({
          data: {
            ownerId,
            name: dto.name,
            nameKey: nameKeyOf(dto.name),
            description: dto.description || null,
          },
          include: detailInclude,
        });
      });
      return toDetail(agent);
    } catch (error) {
      if (isUniqueViolation(error)) throw AgentErrors.nameTaken();
      throw error;
    }
  }

  /** CA-19, CA-22 */
  async get(ownerId: string, id: string): Promise<AgentDetail> {
    const agent = await this.prisma.agent.findFirst({
      where: { id, ownerId },
      include: detailInclude,
    });
    if (!agent) throw AgentErrors.notFound();
    return toDetail(agent);
  }

  /** CA-8 */
  async update(
    ownerId: string,
    id: string,
    dto: UpdateAgentDto,
  ): Promise<AgentDetail> {
    await this.assertOwned(ownerId, id);
    try {
      const agent = await this.prisma.agent.update({
        where: { id },
        data: {
          ...(dto.name !== undefined && {
            name: dto.name,
            nameKey: nameKeyOf(dto.name),
          }),
          ...(dto.description !== undefined && {
            description: dto.description || null,
          }),
        },
        include: detailInclude,
      });
      return toDetail(agent);
    } catch (error) {
      if (isUniqueViolation(error)) throw AgentErrors.nameTaken();
      throw error;
    }
  }

  /** Spec 004, CA-1 a CA-7: reemplaza toda la configuración y se aplica de inmediato (RN-4.6). */
  async updateConfig(
    ownerId: string,
    id: string,
    dto: UpdateAgentConfigDto,
  ): Promise<AgentDetail> {
    await this.assertOwned(ownerId, id);
    const agent = await this.prisma.agent.update({
      where: { id },
      data: {
        welcomeMessage: dto.welcomeMessage ?? null,
        tone: dto.tone,
        extraInstructions: dto.extraInstructions ?? null,
        suggestedQuestions: dto.suggestedQuestions,
        fallbackContact: dto.fallbackContact ?? null,
      },
      include: detailInclude,
    });
    return toDetail(agent);
  }

  /** CA-9, RN-2.8; spec 004 CA-18: solo un Borrador, verificado de forma atómica. */
  async remove(ownerId: string, id: string): Promise<void> {
    const deleted = await this.prisma.agent.deleteMany({
      where: { id, ownerId, status: 'DRAFT' }, // las fuentes caen en cascada
    });
    if (deleted.count === 0) {
      await this.assertOwned(ownerId, id); // 404 si no existe o es ajeno
      throw AgentErrors.published();
    }
    try {
      await this.storage.deletePrefix(`agents/${id}/`); // archivos e imagen
    } catch (error) {
      // Archivos huérfanos: no son accesibles; se registran para limpieza.
      this.logger.error(
        `No se pudieron borrar los archivos del agente ${id}`,
        error,
      );
    }
  }

  /**
   * Spec 004, CA-14 y CA-16: con la fila del agente bloqueada se evalúan los requisitos (RN-4.4)
   * sobre el estado actual, así no se cruza con el worker ni con un borrado de fuentes.
   * Si ya está Publicado no cambia nada (idempotente).
   */
  async publish(ownerId: string, id: string): Promise<AgentDetail> {
    return this.prisma.$transaction(async (tx) => {
      await this.lockOwned(tx, ownerId, id);
      const agent = await tx.agent.findUniqueOrThrow({
        where: { id },
        include: detailInclude,
      });
      const current = toDetail(agent);
      if (agent.status === 'PUBLISHED') return current;
      if (!current.publication.canPublish) {
        throw AgentErrors.notPublishable(current.publication.requirements);
      }
      return toDetail(
        await tx.agent.update({
          where: { id },
          data: { status: 'PUBLISHED', publishedAt: new Date() },
          include: detailInclude,
        }),
      );
    });
  }

  /**
   * Spec 004, CA-17: vuelve a Borrador y conserva todo. Idempotente.
   * RN-4.8: si conservaba conocimiento sin fuentes Listas, como Borrador vuelve a aplicar
   * CA-18 de la 003: se pide un análisis y el worker borra la instantánea.
   */
  async unpublish(ownerId: string, id: string): Promise<AgentDetail> {
    const detail = await this.prisma.$transaction(async (tx) => {
      await this.lockOwned(tx, ownerId, id);
      return toDetail(
        await tx.agent.update({
          where: { id },
          data: { status: 'DRAFT' },
          include: detailInclude,
        }),
      );
    });
    const staleKnowledge =
      detail.analysis.status !== 'NONE' &&
      !detail.processing &&
      !detail.sources.some((s) => s.status === 'READY');
    if (!staleKnowledge) return detail;

    await this.worker.requestAnalysis(id);
    this.worker.kick();
    return this.get(ownerId, id);
  }

  /**
   * Bloquea la fila del agente hasta el fin de la transacción (el worker hace lo mismo al
   * completar una fuente). 404 si no existe o es de otro admin.
   */
  async lockOwned(
    tx: Prisma.TransactionClient,
    ownerId: string,
    id: string,
  ): Promise<{ status: AgentStatus }> {
    const rows = await tx.$queryRaw<{ status: AgentStatus }[]>`
      SELECT "status" FROM "agents"
      WHERE "id" = ${id} AND "ownerId" = ${ownerId}
      FOR UPDATE`;
    if (rows.length === 0) throw AgentErrors.notFound();
    return rows[0];
  }

  /** Devuelve el agente solo si pertenece al admin; si no, 404 (CA-22). */
  async assertOwned(ownerId: string, id: string) {
    const agent = await this.prisma.agent.findFirst({ where: { id, ownerId } });
    if (!agent) throw AgentErrors.notFound();
    return agent;
  }
}
