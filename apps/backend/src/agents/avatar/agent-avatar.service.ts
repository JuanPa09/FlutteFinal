import { Injectable, Logger } from '@nestjs/common';
import type { AuthenticatedUser } from '../../auth/decorators/current-user.decorator.js';
import { PrismaService } from '../../core/prisma/prisma.service.js';
import { FileStorage } from '../../core/storage/file-storage.js';
import { AgentErrors } from '../agent-errors.js';
import { AgentLimits } from '../agent-limits.js';
import { AgentsService } from '../agents.service.js';
import { AvatarError, AvatarProcessor } from './avatar.processor.js';

export interface AvatarFile {
  bytes: Buffer;
  version: string;
}

/** Spec 004, CA-8 a CA-10 (ADR-0007). */
@Injectable()
export class AgentAvatarService {
  private readonly logger = new Logger(AgentAvatarService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly storage: FileStorage,
    private readonly agents: AgentsService,
    private readonly processor: AvatarProcessor,
    private readonly limits: AgentLimits,
  ) {}

  /** CA-8, CA-9 */
  async upload(
    ownerId: string,
    agentId: string,
    bytes: Buffer,
  ): Promise<{ avatarVersion: string }> {
    await this.agents.assertOwned(ownerId, agentId);
    if (bytes.length > this.limits.maxAvatarBytes) {
      throw AgentErrors.imageTooLarge(this.maxAvatarMb());
    }

    let processed;
    try {
      processed = await this.processor.process(bytes);
    } catch (error) {
      if (error instanceof AvatarError) {
        throw error.code === 'UNSUPPORTED_IMAGE_TYPE'
          ? AgentErrors.unsupportedImage()
          : AgentErrors.imageUnreadable();
      }
      throw error;
    }

    // La versión va en la clave: dos subidas simultáneas no pueden dejar el archivo y la
    // versión guardada desalineados. La anterior se borra cuando la nueva ya es la vigente.
    const key = `agents/${agentId}/avatar-${processed.version}.webp`;
    await this.storage.save(key, processed.webp);
    const previous = await this.prisma.agent.findUnique({
      where: { id: agentId },
      select: { avatarKey: true },
    });
    const updated = await this.prisma.agent.updateMany({
      where: { id: agentId, ownerId },
      data: { avatarKey: key, avatarVersion: processed.version },
    });
    if (updated.count === 0) {
      // El agente se eliminó durante la subida.
      await this.deleteQuietly(key);
      throw AgentErrors.notFound();
    }
    if (previous?.avatarKey && previous.avatarKey !== key) {
      await this.deleteQuietly(previous.avatarKey);
    }
    return { avatarVersion: processed.version };
  }

  /**
   * CA-8, CA-10: 404 si el agente no tiene imagen (la app muestra las iniciales).
   * Spec 005, RN-5.5 (ADR-0007): el admin ve la de sus agentes; un consumidor, solo la de un
   * agente Publicado. En cualquier otro caso, 404 como si no existiera.
   */
  async get(viewer: AuthenticatedUser, agentId: string): Promise<AvatarFile> {
    const agent =
      viewer.role === 'ADMIN'
        ? await this.agents.assertOwned(viewer.id, agentId)
        : await this.prisma.agent.findFirst({
            where: { id: agentId, status: 'PUBLISHED' },
          });
    if (!agent) throw AgentErrors.avatarNotFound();
    if (!agent.avatarKey || !agent.avatarVersion) {
      throw AgentErrors.avatarNotFound();
    }
    try {
      return {
        bytes: await this.storage.read(agent.avatarKey),
        version: agent.avatarVersion,
      };
    } catch (error) {
      this.logger.error(`Falta la imagen ${agent.avatarKey}`, error);
      throw AgentErrors.avatarNotFound();
    }
  }

  /** CA-10: vuelve a las iniciales. Idempotente. */
  async remove(ownerId: string, agentId: string): Promise<void> {
    const agent = await this.agents.assertOwned(ownerId, agentId);
    if (!agent.avatarKey) return;
    await this.prisma.agent.updateMany({
      where: { id: agentId, avatarKey: agent.avatarKey },
      data: { avatarKey: null, avatarVersion: null },
    });
    await this.deleteQuietly(agent.avatarKey);
  }

  maxAvatarMb(): number {
    return Math.round(this.limits.maxAvatarBytes / (1024 * 1024));
  }

  private async deleteQuietly(key: string): Promise<void> {
    await this.storage.delete(key).catch((error: unknown) => {
      this.logger.error(`No se pudo borrar la imagen ${key}`, error);
    });
  }
}
