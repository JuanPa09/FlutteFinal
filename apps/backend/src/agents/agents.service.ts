import { Injectable, Logger } from '@nestjs/common';
import { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { FileStorage } from '../core/storage/file-storage.js';
import { AgentErrors } from './agent-errors.js';
import { AgentLimits } from './agent-limits.js';
import {
  AgentDetail,
  AgentSummary,
  nameKeyOf,
  toDetail,
  toSummary,
} from './agents.types.js';
import { CreateAgentDto, UpdateAgentDto } from './dto/agent.dto.js';

const isUniqueViolation = (error: unknown) =>
  error instanceof Prisma.PrismaClientKnownRequestError &&
  error.code === 'P2002';

const detailInclude = {
  sources: { orderBy: { createdAt: 'desc' } },
} satisfies Prisma.AgentInclude;

/** CRUD de agentes. Toda consulta va filtrada por `ownerId` (CA-22). */
@Injectable()
export class AgentsService {
  private readonly logger = new Logger(AgentsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly storage: FileStorage,
    private readonly limits: AgentLimits,
  ) {}

  /** CA-1, CA-2 */
  async list(ownerId: string): Promise<AgentSummary[]> {
    const agents = await this.prisma.agent.findMany({
      where: { ownerId },
      orderBy: { updatedAt: 'desc' },
      include: { _count: { select: { sources: true } } },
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

  /** CA-9, RN-2.8, RN-2.9 */
  async remove(ownerId: string, id: string): Promise<void> {
    const agent = await this.assertOwned(ownerId, id);
    if (agent.status === 'PUBLISHED') throw AgentErrors.published();

    await this.prisma.agent.delete({ where: { id } }); // las fuentes caen en cascada
    try {
      await this.storage.deletePrefix(`agents/${id}/`);
    } catch (error) {
      // Archivos huérfanos: no son accesibles; se registran para limpieza.
      this.logger.error(
        `No se pudieron borrar los archivos del agente ${id}`,
        error,
      );
    }
  }

  /** Devuelve el agente solo si pertenece al admin; si no, 404 (CA-22). */
  async assertOwned(ownerId: string, id: string) {
    const agent = await this.prisma.agent.findFirst({ where: { id, ownerId } });
    if (!agent) throw AgentErrors.notFound();
    return agent;
  }
}
