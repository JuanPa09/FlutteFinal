import { Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import {
  chatAgentInclude,
  ChatErrors,
  ChatThreadView,
  ConversationSummary,
  MESSAGES_PAGE_SIZE,
  SNIPPET_LENGTH,
  toChatAgentView,
  messageInclude,
  toMessageView,
} from './chat.types.js';
import { ReplyHub } from './reply-hub.js';

/** Historial, lista de Conversaciones y reiniciar (spec 006, CA-17 a CA-22). */
@Injectable()
export class ConversationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hub: ReplyHub,
  ) {}

  /** CA-18, CA-19, CA-22: de la más reciente a la más antigua. */
  async list(consumerId: string): Promise<ConversationSummary[]> {
    const conversations = await this.prisma.conversation.findMany({
      where: { consumerId },
      orderBy: [{ lastMessageAt: 'desc' }, { id: 'desc' }],
      include: {
        agent: { include: chatAgentInclude },
        // El último con texto: una respuesta en curso o fallida todavía no tiene.
        messages: {
          where: { text: { not: '' } },
          orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
          take: 1,
        },
      },
    });
    return conversations.map(({ agent, messages: [last] }) => {
      const view = toChatAgentView(agent);
      return {
        agent: {
          id: view.id,
          name: view.name,
          businessName: view.businessName,
          avatarVersion: view.avatarVersion,
          available: view.available,
        },
        lastMessage: last
          ? {
              role: last.role === 'USER' ? 'user' : 'assistant',
              text: last.text.slice(0, SNIPPET_LENGTH),
              createdAt: last.createdAt,
            }
          : null,
      };
    });
  }

  /**
   * CA-2, CA-17, CA-21, CA-22. Sin conversación, un agente Publicado devuelve el historial
   * vacío; uno que no está Publicado (o no existe), 404.
   */
  async thread(
    consumerId: string,
    agentId: string,
    before?: string,
  ): Promise<ChatThreadView> {
    const agent = await this.prisma.agent.findUnique({
      where: { id: agentId },
      include: chatAgentInclude,
    });
    if (!agent) throw ChatErrors.notAvailable();
    const conversation = await this.prisma.conversation.findUnique({
      where: { consumerId_agentId: { consumerId, agentId } },
      select: { id: true },
    });
    if (!conversation) {
      if (agent.status !== 'PUBLISHED') throw ChatErrors.notAvailable();
      return { agent: toChatAgentView(agent), messages: [], olderCursor: null };
    }

    let older = {};
    if (before) {
      const cursor = await this.prisma.chatMessage.findFirst({
        where: { id: before, conversationId: conversation.id },
        select: { id: true, createdAt: true },
      });
      if (!cursor) throw ChatErrors.invalidCursor();
      older = {
        OR: [
          { createdAt: { lt: cursor.createdAt } },
          { createdAt: cursor.createdAt, id: { lt: cursor.id } },
        ],
      };
    }
    const page = await this.prisma.chatMessage.findMany({
      where: { conversationId: conversation.id, ...older },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: MESSAGES_PAGE_SIZE + 1,
      include: messageInclude,
    });
    const hasMore = page.length > MESSAGES_PAGE_SIZE;
    const messages = page.slice(0, MESSAGES_PAGE_SIZE).reverse();
    return {
      agent: toChatAgentView(agent),
      messages: messages.map(toMessageView),
      olderCursor: hasMore ? messages[0].id : null,
    };
  }

  /** CA-20: detiene lo que esté en curso y borra la conversación. Idempotente. */
  async restart(consumerId: string, agentId: string): Promise<void> {
    const conversation = await this.prisma.conversation.findUnique({
      where: { consumerId_agentId: { consumerId, agentId } },
      select: {
        id: true,
        messages: { where: { status: 'STREAMING' }, select: { id: true } },
      },
    });
    if (!conversation) return;
    await Promise.all(conversation.messages.map((m) => this.hub.stop(m.id)));
    await this.prisma.conversation.deleteMany({
      where: { id: conversation.id },
    });
  }
}
