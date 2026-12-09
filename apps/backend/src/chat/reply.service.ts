import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { PrismaService } from '../core/prisma/prisma.service.js';
import type { ChatMessage } from '../generated/prisma/client.js';
import { ChatUsageService, UsageReservation } from './chat-usage.service.js';
import {
  chatPromptInclude,
  ChatErrors,
  ChatMessageView,
  messageInclude,
  toMessageView,
  toPromptInput,
} from './chat.types.js';
import type { SendMessageDto } from './dto/chat.dto.js';
import { ChatModel, ChatModelError } from './model/chat-model.js';
import {
  buildSystemPrompt,
  HISTORY_WINDOW,
  PromptTurn,
  windowMessages,
} from './prompt/agent-prompt.js';
import { ReplyHub, ReplyOutcome } from './reply-hub.js';
import { SseStream } from './sse.js';
import { McpClientFactory } from '../mcp/mcp-client.factory.js';
import { withAgentTools } from './agent-tools.js';
import type { AgentToolContext } from '../mcp/agent-tool-context.js';

/** Un envío ya validado y guardado, listo para transmitirse por SSE. */
export interface PreparedSend {
  user: ChatMessageView;
  reply: ChatMessageView;
}

/**
 * Enviar, reanudar, detener y reintentar (spec 006, CA-3 a CA-8, CA-23, CA-24).
 * Las comprobaciones se hacen antes de abrir el SSE, para responder con errores JSON normales.
 */
@Injectable()
export class ReplyService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hub: ReplyHub,
    private readonly usage: ChatUsageService,
    private readonly model: ChatModel,
    private readonly mcp: McpClientFactory,
  ) {}

  /**
   * Guarda el mensaje y la respuesta `STREAMING`, y empieza a generarla. Con un
   * `clientMessageId` repetido no crea nada: devuelve lo que ya existe (CA-7).
   */
  async send(
    consumerId: string,
    agentId: string,
    dto: SendMessageDto,
  ): Promise<PreparedSend> {
    const result = await this.prisma.$transaction(async (tx) => {
      const agent = await tx.agent.findFirst({
        where: {
          id: agentId,
          status: 'PUBLISHED',
          currentAnalysisId: { not: null },
        },
        select: { id: true },
      });
      const existing = await tx.conversation.findUnique({
        where: { consumerId_agentId: { consumerId, agentId } },
        select: { id: true },
      });
      if (!agent && !existing) throw ChatErrors.notAvailable();

      // El primer mensaje crea la conversación. Dos primeros mensajes a la vez no chocan:
      // ON CONFLICT deja una sola (un upsert de Prisma falla con la restricción única).
      if (!existing) {
        await tx.$executeRaw`
          INSERT INTO conversations (id, "consumerId", "agentId")
          VALUES (${randomUUID()}, ${consumerId}, ${agentId})
          ON CONFLICT ("consumerId", "agentId") DO NOTHING`;
      }
      const conversation =
        existing ??
        (await tx.conversation.findUniqueOrThrow({
          where: { consumerId_agentId: { consumerId, agentId } },
          select: { id: true },
        }));
      // RN-6.4: dos dispositivos no pueden iniciar dos respuestas a la vez.
      await tx.$queryRaw`SELECT id FROM conversations WHERE id = ${conversation.id} FOR UPDATE`;

      const repeated = await tx.chatMessage.findUnique({
        where: {
          conversationId_clientMessageId: {
            conversationId: conversation.id,
            clientMessageId: dto.clientMessageId,
          },
        },
      });
      if (repeated) {
        const reply = await tx.chatMessage.findUnique({
          where: { replyToId: repeated.id },
        });
        if (reply) return { user: repeated, reply, start: null };
      }

      if (!agent) throw ChatErrors.notAvailable(); // CA-23
      const inProgress = await tx.chatMessage.findFirst({
        where: { conversationId: conversation.id, status: 'STREAMING' },
        select: { id: true },
      });
      if (inProgress) throw ChatErrors.replyInProgress();
      const reservation = await this.usage.reserve(consumerId, tx);
      if (!reservation) throw ChatErrors.dailyLimit(); // CA-24: no se guarda nada

      // Fechas explícitas: dentro de una transacción now() es el mismo para los dos.
      const sentAt = new Date();
      const user = await tx.chatMessage.create({
        data: {
          conversationId: conversation.id,
          role: 'USER',
          text: dto.text,
          clientMessageId: dto.clientMessageId,
          createdAt: sentAt,
        },
      });
      const reply = await tx.chatMessage.create({
        data: {
          conversationId: conversation.id,
          role: 'ASSISTANT',
          status: 'STREAMING',
          replyToId: user.id,
          createdAt: new Date(sentAt.getTime() + 1),
        },
      });
      await tx.conversation.update({
        where: { id: conversation.id },
        data: { lastMessageAt: sentAt },
      });
      return {
        user,
        reply,
        start: { conversationId: conversation.id, reservation },
      };
    });

    if (result.start) {
      this.startReply(result.reply.id, consumerId, agentId, result.start);
    }
    return {
      user: toMessageView(result.user),
      reply: toMessageView(result.reply),
    };
  }

  /** Transmite un envío: el mensaje guardado, la respuesta y sus fragmentos. */
  streamSend(prepared: PreparedSend, sse: SseStream): Promise<void> {
    sse.send('message', prepared.user);
    sse.send('reply', prepared.reply);
    return this.pipe(prepared.reply.id, sse);
  }

  /** CA-8: valida que la respuesta sea del consumidor antes de abrir el SSE. */
  async findOwnReply(
    consumerId: string,
    messageId: string,
  ): Promise<ChatMessage> {
    const message = await this.prisma.chatMessage.findFirst({
      where: { id: messageId, role: 'ASSISTANT', conversation: { consumerId } },
    });
    if (!message) throw ChatErrors.messageNotFound();
    return message;
  }

  /** CA-8: reanuda una respuesta; si ya terminó, envía el resultado y cierra. */
  resume(messageId: string, sse: SseStream): Promise<void> {
    return this.pipe(messageId, sse);
  }

  /** CA-5, RN-6.7: detiene y devuelve cómo quedó guardada. Idempotente. */
  async stop(consumerId: string, messageId: string): Promise<ChatMessageView> {
    await this.findOwnReply(consumerId, messageId);
    await this.hub.stop(messageId);
    return toMessageView(
      await this.prisma.chatMessage.findUniqueOrThrow({
        where: { id: messageId },
        include: messageInclude,
      }),
    );
  }

  /**
   * CA-7: vuelve a generar la última respuesta fallida en la misma fila, sin duplicar el
   * mensaje del consumidor.
   */
  async retry(consumerId: string, messageId: string): Promise<ChatMessageView> {
    const reply = await this.prisma.$transaction(async (tx) => {
      const failed = await tx.chatMessage.findFirst({
        where: {
          id: messageId,
          role: 'ASSISTANT',
          conversation: { consumerId },
        },
        include: { conversation: { select: { agentId: true } } },
      });
      if (!failed) throw ChatErrors.messageNotFound();
      await tx.$queryRaw`SELECT id FROM conversations WHERE id = ${failed.conversationId} FOR UPDATE`;
      const current = await tx.chatMessage.findUniqueOrThrow({
        where: { id: messageId },
      });
      const last = await tx.chatMessage.findFirst({
        where: { conversationId: failed.conversationId },
        orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        select: { id: true },
      });
      if (current.status !== 'FAILED' || last?.id !== messageId) {
        throw ChatErrors.notRetryable();
      }
      const agent = await tx.agent.findFirst({
        where: {
          id: failed.conversation.agentId,
          status: 'PUBLISHED',
          currentAnalysisId: { not: null },
        },
        select: { id: true },
      });
      if (!agent) throw ChatErrors.notAvailable();
      const reservation = await this.usage.reserve(consumerId, tx);
      if (!reservation) throw ChatErrors.dailyLimit();

      const updated = await tx.chatMessage.update({
        where: { id: messageId },
        data: {
          status: 'STREAMING',
          failureCode: null,
          text: '',
          completedAt: null,
        },
      });
      return {
        updated,
        agentId: agent.id,
        start: { conversationId: failed.conversationId, reservation },
      };
    });
    this.startReply(messageId, consumerId, reply.agentId, reply.start);
    return toMessageView(reply.updated);
  }

  /** Transmite una respuesta reintentada. */
  streamRetry(reply: ChatMessageView, sse: SseStream): Promise<void> {
    sse.send('reply', reply);
    return this.pipe(reply.id, sse);
  }

  private startReply(
    replyId: string,
    consumerId: string,
    agentId: string,
    {
      conversationId,
      reservation,
    }: { conversationId: string; reservation: UsageReservation },
  ): void {
    this.hub.start(
      replyId,
      async (onText, signal, onActivity, onProposal) => {
        // RN-6.2: configuración y conocimiento vigentes en este momento.
        const agent = await this.prisma.agent.findUnique({
          where: { id: agentId },
          include: chatPromptInclude,
        });
        const input = agent && toPromptInput(agent);
        if (!input)
          throw new ChatModelError(
            'AI_ERROR',
            'El agente no tiene conocimiento',
          );
        const messages = windowMessages(await this.history(conversationId));
        // Spec 007: el catálogo se consulta con el MCP interno de este agente.
        // Spec 008: la identidad de las herramientas la pone el backend.
        const context: AgentToolContext = {
          kind: 'chat',
          agentId,
          consumerId,
          conversationId,
          replyId,
          onProposal,
        };
        return withAgentTools(this.mcp, context, (tools) =>
          this.model.streamReply(
            {
              system: buildSystemPrompt(input),
              messages,
              userId: consumerId,
              tools,
            },
            onText,
            signal,
            onActivity,
          ),
        );
      },
      (outcome) => this.persist(replyId, conversationId, outcome, reservation),
      { kind: 'chat', agentId },
    );
  }

  /** Los mensajes que pueden entrar en la ventana (RN-6.5), del más antiguo al más nuevo. */
  private async history(conversationId: string): Promise<PromptTurn[]> {
    const rows = await this.prisma.chatMessage.findMany({
      where: { conversationId, status: { in: ['COMPLETE', 'STOPPED'] } },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: HISTORY_WINDOW.maxMessages * 2,
      select: { role: true, text: true },
    });
    return rows.reverse().map((m) => ({
      role: m.role === 'USER' ? 'user' : 'assistant',
      text: m.text,
    }));
  }

  /** Guarda el resultado. Si la conversación se reinició o el agente se eliminó, no hay fila. */
  private async persist(
    replyId: string,
    conversationId: string,
    outcome: ReplyOutcome,
    reservation: UsageReservation,
  ): Promise<ChatMessageView | null> {
    const completedAt = new Date();
    if (outcome.status === 'FAILED') {
      await this.usage.release(reservation); // solo cuentan las que tienen respuesta
      // Spec 008 (RN-6.7): de una respuesta fallida no queda nada, tampoco su propuesta.
      await this.prisma.orderProposal.deleteMany({ where: { replyId } });
      await this.prisma.chatMessage.updateMany({
        where: { id: replyId },
        data: {
          status: 'FAILED',
          failureCode: outcome.failureCode,
          text: '',
          completedAt,
        },
      });
    } else {
      await this.prisma.chatMessage.updateMany({
        where: { id: replyId },
        data: {
          status: outcome.status,
          text: outcome.text,
          completedAt,
          model: outcome.usage?.model,
          inputTokens: outcome.usage?.inputTokens,
          outputTokens: outcome.usage?.outputTokens,
          cacheReadTokens: outcome.usage?.cacheReadTokens,
        },
      });
      await this.prisma.conversation.updateMany({
        where: { id: conversationId },
        data: { lastMessageAt: completedAt },
      });
    }
    const saved = await this.prisma.chatMessage.findUnique({
      where: { id: replyId },
      include: messageInclude,
    });
    return saved ? toMessageView(saved) : null;
  }

  /**
   * Suscribe el SSE a la respuesta: `snapshot` con lo acumulado, `delta` y al final `done` o
   * `error`. Si ya no está en curso, envía cómo quedó guardada.
   */
  private async pipe(replyId: string, sse: SseStream): Promise<void> {
    const subscription = this.hub.subscribe<ChatMessageView | null>(
      replyId,
      (event) => {
        if (event.type === 'delta') {
          sse.send('delta', { text: event.text });
        } else if (event.type === 'activity') {
          sse.send('activity', { state: event.activity });
        } else if (event.type === 'proposal') {
          sse.send('proposal', event.proposal);
        } else {
          this.sendFinal(sse, event.result);
          sse.end();
        }
      },
    );
    if (!subscription) {
      const saved = await this.prisma.chatMessage.findUnique({
        where: { id: replyId },
        include: messageInclude,
      });
      this.sendFinal(sse, saved ? toMessageView(saved) : null);
      sse.end();
      return;
    }
    if (subscription.snapshot)
      sse.send('snapshot', { text: subscription.snapshot });
    // Spec 007: al reanudar durante una consulta, la app muestra el aviso.
    if (subscription.activity === 'searching')
      sse.send('activity', { state: 'searching' });
    // Spec 008: la propuesta que ya armó esta respuesta.
    if (subscription.proposal) sse.send('proposal', subscription.proposal);
    // CA-8: desconectarse solo deja de escuchar; la respuesta sigue.
    sse.onClose(subscription.unsubscribe);
  }

  private sendFinal(sse: SseStream, view: ChatMessageView | null): void {
    if (!view) {
      sse.send('error', {
        code: 'NOT_FOUND',
        message: 'La conversación ya no existe',
      });
    } else if (view.status === 'failed') {
      sse.send('error', { ...view.failure, reply: view });
    } else {
      sse.send('done', view);
    }
  }
}
