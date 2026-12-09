import { HttpStatus, Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { AgentErrors } from '../agents/agent-errors.js';
import { AppException } from '../core/errors/app-exception.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { ChatUsageService, UsageReservation } from './chat-usage.service.js';
import {
  chatPromptInclude,
  ChatErrors,
  failureMessage,
  MAX_MESSAGE_CHARS,
  toPromptInput,
} from './chat.types.js';
import type { TestChatDto } from './dto/chat.dto.js';
import { ChatModel } from './model/chat-model.js';
import {
  AgentPromptInput,
  buildSystemPrompt,
  windowMessages,
} from './prompt/agent-prompt.js';
import { ReplyHub } from './reply-hub.js';
import { SseStream } from './sse.js';
import { McpClientFactory } from '../mcp/mcp-client.factory.js';
import { withAgentTools } from './agent-tools.js';

export interface PreparedTest {
  agentId: string;
  input: AgentPromptInput;
  dto: TestChatDto;
  adminId: string;
  reservation: UsageReservation;
}

/**
 * Conversación de prueba del admin (spec 006, CA-25 a CA-27): mismo runtime que el chat del
 * consumidor, sin guardar nada. Como no se guarda, cerrar la conexión la detiene (ADR-0008).
 */
@Injectable()
export class TestChatService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hub: ReplyHub,
    private readonly usage: ChatUsageService,
    private readonly model: ChatModel,
    private readonly mcp: McpClientFactory,
  ) {}

  /** Comprobaciones antes de abrir el SSE (errores JSON normales). */
  async prepare(
    adminId: string,
    agentId: string,
    dto: TestChatDto,
  ): Promise<PreparedTest> {
    const last = dto.messages.at(-1)!;
    const userTooLong = dto.messages.some(
      (m) => m.role === 'user' && m.text.length > MAX_MESSAGE_CHARS,
    );
    if (last.role !== 'user' || !last.text || userTooLong) {
      throw new AppException(
        'VALIDATION_ERROR',
        'Hay campos con errores',
        HttpStatus.BAD_REQUEST,
        {
          fields: {
            messages: [
              userTooLong
                ? 'El mensaje debe tener entre 1 y 2.000 caracteres'
                : 'La conversación debe terminar con un mensaje tuyo',
            ],
          },
        },
      );
    }
    // CA-28: solo sus agentes; para cualquier otro, no existe (como 002, CA-22).
    const agent = await this.prisma.agent.findFirst({
      where: { id: agentId, ownerId: adminId },
      include: chatPromptInclude,
    });
    if (!agent) throw AgentErrors.notFound();
    const input = toPromptInput(agent);
    if (!input) throw ChatErrors.noKnowledge(); // CA-27
    const reservation = await this.usage.reserve(adminId);
    if (!reservation) throw ChatErrors.dailyLimit();
    return { agentId: agent.id, input, dto, adminId, reservation };
  }

  /** Transmite la respuesta: `delta`… y `done` o `error`. */
  stream(
    { agentId, input, dto, adminId, reservation }: PreparedTest,
    sse: SseStream,
  ): void {
    const id = randomUUID();
    this.hub.start(
      id,
      (onText, signal, onActivity, onProposal) =>
        // CA-14 (spec 007): las mismas herramientas, también en Borrador.
        withAgentTools(
          this.mcp,
          { kind: 'test', agentId, onProposal },
          (tools) =>
            this.model.streamReply(
              {
                system: buildSystemPrompt(input),
                messages: windowMessages(dto.messages),
                userId: adminId,
                tools,
              },
              onText,
              signal,
              onActivity,
            ),
        ),
      async (outcome) => {
        if (outcome.status === 'FAILED') await this.usage.release(reservation);
        return outcome;
      },
      { kind: 'test', agentId },
    );
    const subscription = this.hub.subscribe(id, (event) => {
      if (event.type === 'delta') {
        sse.send('delta', { text: event.text });
        return;
      }
      if (event.type === 'activity') {
        sse.send('activity', { state: event.activity });
        return;
      }
      if (event.type === 'proposal') {
        sse.send('proposal', event.proposal);
        return;
      }
      const { outcome } = event;
      if (outcome.status === 'FAILED') {
        sse.send('error', {
          code: outcome.failureCode,
          message: failureMessage(outcome.failureCode),
        });
      } else {
        sse.send('done', {
          status: outcome.status === 'STOPPED' ? 'stopped' : 'complete',
          text: outcome.text,
        });
      }
      sse.end();
    });
    // CA-26: no se guarda, así que desconectarse (salir, "Detener") la detiene.
    sse.onClose(() => {
      subscription?.unsubscribe();
      void this.hub.stop(id);
    });
  }
}
