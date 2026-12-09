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
  ChatUsageReport,
  ReplyActivity,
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
  /** Spec 007, CA-10 */
  private readonly maxToolCalls: number;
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
    this.maxToolCalls = Number(config.get('CHAT_MAX_TOOL_CALLS') ?? 5);
    this.client = client;
  }

  /**
   * Plan 006 §6.1 y plan 007 §5.2: con herramientas, repite `tool_use → tool_result` hasta
   * que el modelo responde, con a lo sumo `maxToolCalls` consultas. Agotadas, la última llamada
   * va con `tool_choice: none`. Los fragmentos de todas las llamadas forman una sola respuesta.
   */
  async streamReply(
    request: ChatRequest,
    onText: (delta: string) => void,
    signal: AbortSignal,
    onActivity: (activity: ReplyActivity) => void = () => {},
  ): Promise<ChatReplyResult> {
    const aborted = (): ChatReplyResult => ({
      stopReason: 'aborted',
      usage: total,
    });
    let total = null as ChatUsageReport | null;
    if (signal.aborted) return aborted();

    const tools = request.tools;
    const messages: Anthropic.MessageParam[] = [...request.messages];
    let toolCalls = 0;
    let wroteText = false;
    // Tope de seguridad: las consultas permitidas más la respuesta final.
    const maxRounds = this.maxToolCalls + 1;

    for (let round = 0; round < maxRounds; round++) {
      const canUseTools = toolCalls < this.maxToolCalls;
      let message: Anthropic.Message;
      try {
        const stream = this.getClient().messages.stream(
          {
            model: this.model,
            max_tokens: this.maxTokens,
            // El razonamiento no se muestra; omitirlo acorta la espera del primer texto.
            thinking: { type: 'adaptive', display: 'omitted' },
            output_config: { effort: this.effort },
            system: request.system,
            messages,
            ...(tools && {
              tools: tools.definitions,
              // CA-10: sin consultas disponibles, el modelo responde con lo que ya sabe.
              ...(!canUseTools && { tool_choice: { type: 'none' as const } }),
            }),
            // Reutiliza la conversación de un turno al siguiente (la documentación ya tiene su punto).
            cache_control: { type: 'ephemeral' },
            metadata: { user_id: opaqueUserId(request.userId) },
          },
          { signal },
        );
        let firstInRound = true;
        stream.on('text', (delta) => {
          if (firstInRound) {
            firstInRound = false;
            if (round > 0) onActivity('writing');
            if (wroteText) onText('\n\n');
          }
          wroteText = true;
          onText(delta);
        });
        message = await stream.finalMessage();
      } catch (error) {
        if (signal.aborted || error instanceof Anthropic.APIUserAbortError) {
          return aborted();
        }
        throw this.mapError(error);
      }

      total = {
        model: message.model,
        inputTokens: (total?.inputTokens ?? 0) + message.usage.input_tokens,
        outputTokens: (total?.outputTokens ?? 0) + message.usage.output_tokens,
        cacheCreationTokens:
          (total?.cacheCreationTokens ?? 0) +
          (message.usage.cache_creation_input_tokens ?? 0),
        cacheReadTokens:
          (total?.cacheReadTokens ?? 0) +
          (message.usage.cache_read_input_tokens ?? 0),
      };

      if (message.stop_reason === 'refusal') {
        throw new ChatModelError(
          'AI_REFUSED',
          message.stop_details?.explanation ?? undefined,
        );
      }

      if (message.stop_reason === 'tool_use' && tools) {
        onActivity('searching');
        const results: Anthropic.ToolResultBlockParam[] = [];
        for (const block of message.content) {
          if (block.type !== 'tool_use') continue;
          results.push(await this.runTool(block, tools, toolCalls, signal));
          if (signal.aborted) return aborted();
          toolCalls++;
        }
        // El turno del asistente va completo (también el razonamiento) para continuar.
        messages.push(
          { role: 'assistant', content: message.content },
          { role: 'user', content: results },
        );
        continue;
      }

      const truncated =
        message.stop_reason === 'max_tokens' ||
        message.stop_reason === 'model_context_window_exceeded';
      if (truncated) {
        this.logger.warn(`Respuesta cortada por ${message.stop_reason}`);
      }
      return { stopReason: truncated ? 'max_tokens' : 'end', usage: total };
    }
    this.logger.warn('El agente agotó las llamadas de una respuesta');
    return { stopReason: 'end', usage: total };
  }

  /**
   * Una consulta (plan 007 §5.2). Pasado el límite, o con una entrada que no es un objeto, o
   * si la herramienta falla (CA-11), devuelve un error que el modelo entiende.
   */
  private async runTool(
    block: Anthropic.ToolUseBlock,
    tools: NonNullable<ChatRequest['tools']>,
    used: number,
    signal: AbortSignal,
  ): Promise<Anthropic.ToolResultBlockParam> {
    const result = (content: string, isError: boolean) => ({
      type: 'tool_result' as const,
      tool_use_id: block.id,
      content,
      ...(isError && { is_error: true }),
    });
    if (used >= this.maxToolCalls) {
      return result(
        'Límite de consultas alcanzado: responde con lo que ya sabes.',
        true,
      );
    }
    const input = block.input;
    if (typeof input !== 'object' || input === null || Array.isArray(input)) {
      return result('Entrada inválida: debe ser un objeto JSON.', true);
    }
    try {
      const { text, isError } = await tools.call(
        block.name,
        input as Record<string, unknown>,
        signal,
      );
      return result(text || '(sin resultado)', isError);
    } catch (error) {
      if (signal.aborted) return result('Consulta detenida.', true);
      this.logger.error(`Falló la herramienta ${block.name}`, error as Error);
      return result('No se pudo consultar el catálogo.', true);
    }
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
