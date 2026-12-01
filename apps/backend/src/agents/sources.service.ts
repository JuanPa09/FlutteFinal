import { Injectable } from '@nestjs/common';
import { Prisma, Source } from '../generated/prisma/client.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import {
  InvalidUrlError,
  normalizeUrl,
} from '../core/security/url-normalizer.js';
import { UrlSafetyPolicy } from '../core/security/url-safety-policy.js';
import { AgentErrors } from './agent-errors.js';
import { AgentLimits } from './agent-limits.js';
import { AgentsService } from './agents.service.js';
import { SourceView, toSourceView } from './agents.types.js';

const isUniqueViolation = (error: unknown) =>
  error instanceof Prisma.PrismaClientKnownRequestError &&
  error.code === 'P2002';

type Tx = Prisma.TransactionClient;

/** Fuentes de un agente (spec 002). Siempre se verifica primero que el agente sea del admin. */
@Injectable()
export class SourcesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly agents: AgentsService,
    private readonly limits: AgentLimits,
    private readonly urlPolicy: UrlSafetyPolicy,
  ) {}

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
