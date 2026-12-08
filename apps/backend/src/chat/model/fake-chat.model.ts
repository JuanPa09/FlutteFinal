import { Injectable } from '@nestjs/common';
import {
  ChatModel,
  ChatModelError,
  ChatReplyResult,
  ChatRequest,
} from './chat-model.js';

/** Marcadores que entiende el modelo falso, solo para pruebas (plan 006 §6.3). */
export const FAKE_MARKERS = {
  /** Falla como si la IA no estuviera disponible. */
  fail: '[falla]',
  /** Un fragmento cada 200 ms durante ~6 s: para detener y reanudar. */
  slow: '[lento]',
  /** Responde con formato básico y un enlace (CA-9). */
  format: '[formato]',
} as const;

export const FAKE_SLOW_DELAY_MS = 200;
const FAKE_SLOW_CHUNKS = 30;

export const FAKE_FORMAT_REPLY =
  '## Jabones\n\n**Avena**: Q25 y *Lavanda*: Q30.\n\n- Piel sensible\n- Sin perfume\n\nMás en https://example.com/jabones';

/** "Respuesta de prueba de <agente> a: «<último mensaje>»", partida en palabras. */
export function fakeReplyText(agentName: string, lastUserText: string): string {
  return `Respuesta de prueba de ${agentName} a: «${lastUserText}»`;
}

/**
 * Modelo determinista y sin costo (AI_PROVIDER=fake): para e2e e integración en simulador.
 * El comportamiento real de Claude se valida con la evaluación (plan 006 §8.3).
 */
@Injectable()
export class FakeChatModel extends ChatModel {
  async streamReply(
    request: ChatRequest,
    onText: (delta: string) => void,
    signal: AbortSignal,
  ): Promise<ChatReplyResult> {
    const last = request.messages.at(-1);
    const lastText = typeof last?.content === 'string' ? last.content : '';
    const agentName =
      /Nombre: (.+)/.exec(request.system.map((b) => b.text).join('\n'))?.[1] ??
      'el agente';

    if (lastText.includes(FAKE_MARKERS.fail)) {
      throw new ChatModelError('AI_UNAVAILABLE', 'Fallo simulado');
    }

    const slow = lastText.includes(FAKE_MARKERS.slow);
    const text = lastText.includes(FAKE_MARKERS.format)
      ? FAKE_FORMAT_REPLY
      : fakeReplyText(agentName, lastText);
    const chunks = slow
      ? Array.from({ length: FAKE_SLOW_CHUNKS }, (_, i) => `parte ${i + 1}. `)
      : (text.match(/\S+\s*/g) ?? [text]);

    for (const chunk of chunks) {
      if (signal.aborted) return { stopReason: 'aborted', usage: null };
      await wait(slow ? FAKE_SLOW_DELAY_MS : 1, signal);
      if (signal.aborted) return { stopReason: 'aborted', usage: null };
      onText(chunk);
    }
    return {
      stopReason: 'end',
      usage: {
        model: 'fake',
        inputTokens: 0,
        outputTokens: chunks.length,
        cacheReadTokens: 0,
      },
    };
  }
}

function wait(ms: number, signal: AbortSignal): Promise<void> {
  return new Promise((resolve) => {
    const timer = setTimeout(done, ms);
    signal.addEventListener('abort', done, { once: true });
    function done() {
      clearTimeout(timer);
      signal.removeEventListener('abort', done);
      resolve();
    }
  });
}
