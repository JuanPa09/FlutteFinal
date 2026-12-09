import type Anthropic from '@anthropic-ai/sdk';

/** Resultado de una herramienta, listo para un `tool_result`. */
export interface ToolCallResult {
  text: string;
  isError: boolean;
}

/**
 * Herramientas del agente para una respuesta (spec 007, plan §4.3). Las implementa el cliente
 * del MCP interno; la identidad ya viene incorporada, nunca la pone el modelo.
 */
export interface AgentTools {
  definitions: Anthropic.Tool[];
  call(
    name: string,
    input: Record<string, unknown>,
    signal: AbortSignal,
  ): Promise<ToolCallResult>;
  close(): Promise<void>;
}

/** Lo que el runtime le pide al modelo (plan 006 §6). */
export interface ChatRequest {
  system: Anthropic.TextBlockParam[];
  messages: Anthropic.MessageParam[];
  /** Id del usuario del backend: se envía como hash, nunca en claro. */
  userId: string;
  /** Spec 007: herramientas del catálogo; sin ellas, el agente solo responde. */
  tools?: AgentTools;
}

export interface ChatUsageReport {
  model: string;
  inputTokens: number;
  outputTokens: number;
  cacheReadTokens: number;
  /** Tokens escritos en la caché (se cobran a 1,25× la entrada). Opcional: solo para medir costos. */
  cacheCreationTokens?: number;
}

/**
 * - `end`: terminó normalmente.
 * - `max_tokens`: se cortó por longitud; se guarda lo generado (plan §6.1).
 * - `aborted`: se detuvo con la señal (CA-5).
 */
export interface ChatReplyResult {
  stopReason: 'end' | 'max_tokens' | 'aborted';
  /** null si se detuvo antes de recibir el uso de tokens. */
  usage: ChatUsageReport | null;
}

/** Fallos de una respuesta. Se guardan en `ChatMessage.failureCode`. */
export type ChatFailureCode =
  | 'AI_NOT_CONFIGURED'
  | 'AI_UNAVAILABLE'
  | 'AI_REFUSED'
  | 'AI_ERROR'
  /** El servidor se reinició con la respuesta en curso (ADR-0008). */
  | 'AI_INTERRUPTED'
  /** Spec 012 (CA-5): dos veces seguidas la respuesta solo traía marcas internas o nada. */
  | 'AI_INVALID_REPLY';

export class ChatModelError extends Error {
  constructor(
    readonly code: ChatFailureCode,
    detail?: string,
  ) {
    super(detail ?? code);
  }
}

/** Spec 007, CA-9: el agente consulta el catálogo o vuelve a escribir. */
export type ReplyActivity = 'searching' | 'writing';

/** Genera la respuesta del agente en fragmentos. */
export abstract class ChatModel {
  /**
   * Llama a `onText` con cada fragmento, en orden, y a `onActivity` cuando consulta
   * herramientas (spec 007). Si `signal` se aborta, devuelve `stopReason: 'aborted'` (no
   * lanza). Ante un fallo lanza `ChatModelError`.
   */
  abstract streamReply(
    request: ChatRequest,
    onText: (delta: string) => void,
    signal: AbortSignal,
    onActivity?: (activity: ReplyActivity) => void,
  ): Promise<ChatReplyResult>;
}
