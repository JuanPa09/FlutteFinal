import type Anthropic from '@anthropic-ai/sdk';

/** Lo que el runtime le pide al modelo (plan 006 §6). */
export interface ChatRequest {
  system: Anthropic.TextBlockParam[];
  messages: Anthropic.MessageParam[];
  /** Id del usuario del backend: se envía como hash, nunca en claro. */
  userId: string;
}

export interface ChatUsageReport {
  model: string;
  inputTokens: number;
  outputTokens: number;
  cacheReadTokens: number;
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
  | 'AI_INTERRUPTED';

export class ChatModelError extends Error {
  constructor(
    readonly code: ChatFailureCode,
    detail?: string,
  ) {
    super(detail ?? code);
  }
}

/** Genera la respuesta del agente en fragmentos. */
export abstract class ChatModel {
  /**
   * Llama a `onText` con cada fragmento, en orden. Si `signal` se aborta, devuelve
   * `stopReason: 'aborted'` (no lanza). Ante un fallo lanza `ChatModelError`.
   */
  abstract streamReply(
    request: ChatRequest,
    onText: (delta: string) => void,
    signal: AbortSignal,
  ): Promise<ChatReplyResult>;
}
