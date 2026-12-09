import { Injectable } from '@nestjs/common';
import {
  ChatModel,
  ChatModelError,
  ChatReplyResult,
  ChatRequest,
  ReplyActivity,
} from './chat-model.js';

/** Marcadores que entiende el modelo falso, solo para pruebas (plan 006 §6.3). */
export const FAKE_MARKERS = {
  /** Falla como si la IA no estuviera disponible. */
  fail: '[falla]',
  /** Un fragmento cada 200 ms durante ~6 s: para detener y reanudar. */
  slow: '[lento]',
  /** Responde con formato básico y un enlace (CA-9). */
  format: '[formato]',
  /** Spec 007: `[buscar <texto>]` consulta el catálogo con search_products. */
  search: '[buscar',
  /** Spec 008: `[pedir <producto> x<n>]` propone un pedido; `[estado]` consulta los pedidos. */
  order: '[pedir',
  status: '[estado]',
  /** Spec 012: una marca interna partida en fragmentos y después texto normal. */
  mark: '[marca]',
  /** Spec 012: solo marcas y espacios, en cada intento (termina en AI_INVALID_REPLY). */
  garbage: '[basura]',
} as const;

/** Spec 012: lo que emite el modelo falso con `[marca]` y `[basura]`. */
export const FAKE_MARK_CHUNKS = [
  'antml:reas',
  'oning_effort=5',
  '\n\n',
  'Respuesta con una marca quitada.',
];
export const FAKE_GARBAGE_CHUNKS = [
  ' ',
  'antml:reasoning_',
  'effort=5',
  '\n\nantml:x',
  '\n',
];

/** Spec 007: lo que tarda la "consulta" falsa, para que la app alcance a mostrar el aviso. */
export const FAKE_SEARCH_DELAY_MS = 300;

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
    onActivity: (activity: ReplyActivity) => void = () => {},
  ): Promise<ChatReplyResult> {
    const last = request.messages.at(-1);
    const lastText = typeof last?.content === 'string' ? last.content : '';
    const agentName =
      /Nombre: (.+)/.exec(request.system.map((b) => b.text).join('\n'))?.[1] ??
      'el agente';

    if (lastText.includes(FAKE_MARKERS.fail)) {
      throw new ChatModelError('AI_UNAVAILABLE', 'Fallo simulado');
    }
    for (const [marker, chunks] of [
      [FAKE_MARKERS.mark, FAKE_MARK_CHUNKS],
      [FAKE_MARKERS.garbage, FAKE_GARBAGE_CHUNKS],
    ] as const) {
      if (lastText.includes(marker)) {
        for (const chunk of chunks) {
          if (signal.aborted) return { stopReason: 'aborted', usage: null };
          onText(chunk);
          await new Promise((r) => setImmediate(r));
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

    const slow = lastText.includes(FAKE_MARKERS.slow);
    const search = /\[buscar ([^\]]*)\]/.exec(lastText);
    const order = /\[pedir ([^\]]*?) x(\d+)\]/.exec(lastText);
    const text = search
      ? await fakeSearch(request, search[1], signal, onActivity)
      : order
        ? await fakeTool(
            request,
            'propose_order',
            { items: [{ product: order[1], quantity: Number(order[2]) }] },
            signal,
            onActivity,
          )
        : lastText.includes(FAKE_MARKERS.status)
          ? await fakeTool(request, 'get_order_status', {}, signal, onActivity)
          : lastText.includes(FAKE_MARKERS.format)
            ? FAKE_FORMAT_REPLY
            : fakeReplyText(agentName, lastText);
    if (signal.aborted) return { stopReason: 'aborted', usage: null };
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

/**
 * Spec 007: consulta search_products como lo haría Claude y responde con el resultado:
 * "Encontré 2 productos: Vela de lavanda (Q45.00), …".
 */
async function fakeSearch(
  request: ChatRequest,
  query: string,
  signal: AbortSignal,
  onActivity: (activity: ReplyActivity) => void,
): Promise<string> {
  if (!request.tools) return 'No tengo herramientas de catálogo';
  onActivity('searching');
  await wait(FAKE_SEARCH_DELAY_MS, signal);
  if (signal.aborted) return '';
  const { text, isError } = await request.tools.call(
    'search_products',
    { query },
    signal,
  );
  onActivity('writing');
  if (isError) return `No pude consultar el catálogo: ${text}`;
  const { total, products } = JSON.parse(text) as {
    total: number;
    products: { name: string; price: string | null; availability: string }[];
  };
  if (total === 0) return 'No encontré productos con ese nombre';
  const list = products
    .map((p) => `${p.name} (${p.price ? `Q${p.price}` : p.availability})`)
    .join(', ');
  return `Encontré ${total} ${total === 1 ? 'producto' : 'productos'}: ${list}`;
}

/** Spec 008: llama una herramienta y responde con lo que devolvió (o el error). */
async function fakeTool(
  request: ChatRequest,
  name: string,
  input: Record<string, unknown>,
  signal: AbortSignal,
  onActivity: (activity: ReplyActivity) => void,
): Promise<string> {
  if (!request.tools?.definitions.some((d) => d.name === name)) {
    return 'No puedo tomar pedidos por este chat';
  }
  onActivity('searching');
  const { text, isError } = await request.tools.call(name, input, signal);
  onActivity('writing');
  return isError ? `No pude hacerlo: ${text}` : text;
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
