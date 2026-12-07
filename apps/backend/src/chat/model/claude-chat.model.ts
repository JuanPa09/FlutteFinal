import Anthropic from '@anthropic-ai/sdk';
import { createHash } from 'node:crypto';
import { Inject, Injectable, Logger, Optional } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  classifyAnthropicError,
  createAnthropicClient,
} from '../../core/ai/anthropic-errors.js';
import {
  ChatModel,
  ChatModelError,
  ChatReplyResult,
  ChatRequest,
} from './chat-model.js';

/** Inyectable en tests para no llamar a la API real. */
export const CHAT_ANTHROPIC_CLIENT = Symbol('CHAT_ANTHROPIC_CLIENT');

type Effort = 'low' | 'medium' | 'high' | 'xhigh' | 'max';

/** Hash opaco del usuario para `metadata.user_id` (sin datos personales). */
export function opaqueUserId(userId: string): string {
  return createHash('sha256').update(userId).digest('hex').slice(0, 32);
}

/** Respuestas del chat con la API de Claude (plan 006 §6.1). Solo se usa en el backend. */
@Injectable()
export class ClaudeChatModel extends ChatModel {
  private readonly logger = new Logger(ClaudeChatModel.name);
  private readonly model: string;
  private readonly effort: Effort;
  private readonly maxTokens: number;
  private readonly apiKey: string | undefined;
  private client?: Anthropic;

  constructor(
    config: ConfigService,
    @Optional() @Inject(CHAT_ANTHROPIC_CLIENT) client?: Anthropic,
  ) {
    super();
    this.model =
      config.get<string>('ANTHROPIC_CHAT_MODEL') ||
      config.get<string>('ANTHROPIC_MODEL') ||
      'claude-opus-5-5';
    this.effort = config.get<Effort>('ANTHROPIC_CHAT_EFFORT') ?? 'low';
    this.maxTokens = Number(config.get('ANTHROPIC_CHAT_MAX_TOKENS') ?? 8192);
    this.apiKey = config.get<string>('ANTHROPIC_API_KEY') || undefined;
    this.client = client;
  }

  async streamReply(
    request: ChatRequest,
    onText: (delta: string) => void,
    signal: AbortSignal,
  ): Promise<ChatReplyResult> {
    if (signal.aborted) return { stopReason: 'aborted', usage: null };
    let message;
    try {
      const stream = this.getClient().messages.stream(
        {
          model: this.model,
          max_tokens: this.maxTokens,
          // El razonamiento no se muestra; omitirlo acorta la espera del primer texto.
          thinking: { type: 'adaptive', display: 'omitted' },
          output_config: { effort: this.effort },
          system: request.system,
          messages: request.messages,
          // Reutiliza la conversación de un turno al siguiente (la documentación ya tiene su punto).
          cache_control: { type: 'ephemeral' },
          metadata: { user_id: opaqueUserId(request.userId) },
        },
        { signal },
      );
      stream.on('text', (delta) => onText(delta));
      message = await stream.finalMessage();
    } catch (error) {
      if (signal.aborted || error instanceof Anthropic.APIUserAbortError) {
        return { stopReason: 'aborted', usage: null };
      }
      throw this.mapError(error);
    }

    if (message.stop_reason === 'refusal') {
      throw new ChatModelError(
        'AI_REFUSED',
        message.stop_details?.explanation ?? undefined,
      );
    }
    const usage = {
      model: message.model,
      inputTokens: message.usage.input_tokens,
      outputTokens: message.usage.output_tokens,
      cacheReadTokens: message.usage.cache_read_input_tokens ?? 0,
    };
    const truncated =
      message.stop_reason === 'max_tokens' ||
      message.stop_reason === 'model_context_window_exceeded';
    if (truncated) {
      this.logger.warn(`Respuesta cortada por ${message.stop_reason}`);
    }
    return { stopReason: truncated ? 'max_tokens' : 'end', usage };
  }

  private getClient(): Anthropic {
    try {
      this.client ??= createAnthropicClient(this.apiKey);
    } catch (error) {
      throw new ChatModelError('AI_NOT_CONFIGURED', (error as Error).message);
    }
    return this.client;
  }

  private mapError(error: unknown): ChatModelError {
    if (error instanceof ChatModelError) return error;
    const { kind, status, message } = classifyAnthropicError(error);
    switch (kind) {
      case 'not_configured':
        return new ChatModelError('AI_NOT_CONFIGURED', message);
      case 'unavailable':
        return new ChatModelError('AI_UNAVAILABLE', message);
      case 'error':
        this.logger.error(`Error de la API de Claude (${status}): ${message}`);
        return new ChatModelError('AI_ERROR', message);
      case 'unknown':
        this.logger.error('Error inesperado en el chat', error as Error);
        return new ChatModelError('AI_ERROR', message);
    }
  }
}
