import Anthropic from '@anthropic-ai/sdk';
import { ConfigService } from '@nestjs/config';
import type { AgentTools, ChatRequest, ReplyActivity } from './chat-model.js';
import { ClaudeChatModel } from './claude-chat.model.js';

/** Una ronda simulada: los fragmentos de texto y el mensaje final. */
interface Round {
  deltas?: string[];
  content: unknown[];
  stop_reason: string;
  /** Si se define, la ronda espera a que se aborte la señal. */
  hang?: boolean;
}

const usage = {
  input_tokens: 100,
  output_tokens: 10,
  cache_read_input_tokens: 50,
  cache_creation_input_tokens: 30,
};

const toolUse = (id: string, query: string) => ({
  type: 'tool_use',
  id,
  name: 'search_products',
  input: { query },
});

/** Cliente simulado con varias rondas en orden; guarda una copia de cada petición. */
function sequenceClient(rounds: Round[]) {
  const calls: Record<string, unknown>[] = [];
  const client = {
    messages: {
      stream: (
        params: Record<string, unknown>,
        options: { signal: AbortSignal },
      ) => {
        calls.push(structuredClone(params));
        const round = rounds.shift() ?? {
          content: [],
          stop_reason: 'end_turn',
        };
        let onText: ((d: string) => void) | undefined;
        return {
          on(event: string, listener: (d: string) => void) {
            if (event === 'text') onText = listener;
            return this;
          },
          finalMessage: async () => {
            for (const d of round.deltas ?? []) onText?.(d);
            if (round.hang) {
              await new Promise((_, reject) =>
                options.signal.addEventListener('abort', () =>
                  reject(new Anthropic.APIUserAbortError()),
                ),
              );
            }
            return {
              model: 'claude-opus-5-5',
              stop_reason: round.stop_reason,
              stop_details: null,
              content: round.content,
              usage,
            };
          },
        };
      },
    },
  };
  return { client: client as unknown as Anthropic, calls };
}

/** Herramientas simuladas: responden con el texto de la búsqueda. */
function fakeTools(
  answer: (name: string, input: Record<string, unknown>) => Promise<string> = (
    _,
    input,
  ) => Promise.resolve(`resultado de ${String(input.query)}`),
) {
  const called: { name: string; input: Record<string, unknown> }[] = [];
  const tools: AgentTools = {
    definitions: [
      {
        name: 'search_products',
        description: 'Busca',
        input_schema: { type: 'object', properties: {} },
      },
    ],
    async call(name, input) {
      called.push({ name, input });
      return { text: await answer(name, input), isError: false };
    },
    close: () => Promise.resolve(),
  };
  return { tools, called };
}

const config = (values: Record<string, unknown> = {}) =>
  ({ get: (key: string) => values[key] }) as ConfigService;

const request = (tools: AgentTools): ChatRequest => ({
  system: [{ type: 'text', text: 'reglas' }],
  messages: [{ role: 'user', content: '¿Tienen lavanda?' }],
  userId: 'u1',
  tools,
});

async function run(
  rounds: Round[],
  tools: AgentTools,
  options: { signal?: AbortSignal; values?: Record<string, unknown> } = {},
) {
  const { client, calls } = sequenceClient(rounds);
  const text: string[] = [];
  const activity: ReplyActivity[] = [];
  const result = await new ClaudeChatModel(
    config(options.values),
    client,
  ).streamReply(
    request(tools),
    (d) => text.push(d),
    options.signal ?? new AbortController().signal,
    (a) => activity.push(a),
  );
  return { result, calls, text: text.join(''), activity };
}

describe('ClaudeChatModel con herramientas (plan 007 §5.2)', () => {
  it('tool_use → tool_result → respuesta; avisa la actividad y suma el uso', async () => {
    const { tools, called } = fakeTools();
    const thinking = { type: 'thinking', thinking: '', signature: 'firma' };
    const { result, calls, text, activity } = await run(
      [
        {
          deltas: ['Déjame revisar.'],
          content: [
            thinking,
            { type: 'text', text: 'Déjame revisar.' },
            toolUse('t1', 'lavanda'),
          ],
          stop_reason: 'tool_use',
        },
        {
          deltas: ['Cuesta ', 'Q45.'],
          content: [{ type: 'text', text: 'Cuesta Q45.' }],
          stop_reason: 'end_turn',
        },
      ],
      tools,
    );

    expect(called).toEqual([
      { name: 'search_products', input: { query: 'lavanda' } },
    ]);
    expect(text).toBe('Déjame revisar.\n\nCuesta Q45.');
    expect(activity).toEqual(['searching', 'writing']);
    expect(result).toEqual({
      stopReason: 'end',
      usage: {
        model: 'claude-opus-5-5',
        inputTokens: 200,
        outputTokens: 20,
        cacheReadTokens: 100,
        cacheCreationTokens: 60,
      },
    });

    expect(calls[0].tools).toEqual(tools.definitions);
    expect(calls[0].tool_choice).toBeUndefined();
    // El turno siguiente lleva el contenido completo del asistente (con el razonamiento).
    const messages = calls[1].messages as Anthropic.MessageParam[];
    expect(messages).toHaveLength(3);
    expect(messages[1]).toEqual({
      role: 'assistant',
      content: [
        thinking,
        { type: 'text', text: 'Déjame revisar.' },
        toolUse('t1', 'lavanda'),
      ],
    });
    expect(messages[2]).toEqual({
      role: 'user',
      content: [
        {
          type: 'tool_result',
          tool_use_id: 't1',
          content: 'resultado de lavanda',
        },
      ],
    });
  });

  it('sin texto antes de la consulta no agrega separador', async () => {
    const { tools } = fakeTools();
    const { text } = await run(
      [
        { content: [toolUse('t1', 'x')], stop_reason: 'tool_use' },
        { deltas: ['Listo'], content: [], stop_reason: 'end_turn' },
      ],
      tools,
    );
    expect(text).toBe('Listo');
  });

  it('CA-10: con 5 consultas usadas, la última llamada va con tool_choice none', async () => {
    const { tools, called } = fakeTools();
    const rounds: Round[] = [
      ...Array.from({ length: 5 }, (_, i) => ({
        content: [toolUse(`t${i}`, `q${i}`)],
        stop_reason: 'tool_use',
      })),
      { deltas: ['Fin'], content: [], stop_reason: 'end_turn' },
    ];
    const { calls, text } = await run(rounds, tools);
    expect(called).toHaveLength(5);
    expect(calls).toHaveLength(6);
    expect(calls.slice(0, 5).every((c) => c.tool_choice === undefined)).toBe(
      true,
    );
    expect(calls[5].tool_choice).toEqual({ type: 'none' });
    expect(text).toBe('Fin');
  });

  it('CA-10: consultas en paralelo cuentan para el mismo límite', async () => {
    const { tools, called } = fakeTools();
    const { calls } = await run(
      [
        {
          content: Array.from({ length: 7 }, (_, i) =>
            toolUse(`t${i}`, `q${i}`),
          ),
          stop_reason: 'tool_use',
        },
        { deltas: ['Fin'], content: [], stop_reason: 'end_turn' },
      ],
      tools,
    );
    expect(called).toHaveLength(5);
    const results = (calls[1].messages as Anthropic.MessageParam[])[2]
      .content as Anthropic.ToolResultBlockParam[];
    expect(results).toHaveLength(7);
    expect(results.slice(5).every((r) => r.is_error)).toBe(true);
    expect(results[6].content).toContain('Límite de consultas');
    expect(calls[1].tool_choice).toEqual({ type: 'none' });
  });

  it('el límite se configura por entorno', async () => {
    const { tools, called } = fakeTools();
    const { calls } = await run(
      [
        { content: [toolUse('t1', 'a')], stop_reason: 'tool_use' },
        { content: [toolUse('t2', 'b')], stop_reason: 'tool_use' },
        { deltas: ['Fin'], content: [], stop_reason: 'end_turn' },
      ],
      tools,
      { values: { CHAT_MAX_TOOL_CALLS: 2 } },
    );
    expect(called).toHaveLength(2);
    expect(calls[2].tool_choice).toEqual({ type: 'none' });
  });

  it('tope de seguridad: si el modelo insiste en herramientas, termina igual', async () => {
    const { tools } = fakeTools();
    const { calls, result } = await run(
      Array.from({ length: 10 }, (_, i) => ({
        content: [toolUse(`t${i}`, 'x')],
        stop_reason: 'tool_use',
      })),
      tools,
    );
    expect(calls).toHaveLength(6);
    expect(result.stopReason).toBe('end');
  });

  it('CA-11: si una herramienta falla, vuelve como error y la respuesta sigue', async () => {
    const { tools } = fakeTools(() => Promise.reject(new Error('base caída')));
    const { calls, text } = await run(
      [
        { content: [toolUse('t1', 'x')], stop_reason: 'tool_use' },
        {
          deltas: ['No pude consultarlo'],
          content: [],
          stop_reason: 'end_turn',
        },
      ],
      tools,
    );
    const [result] = (calls[1].messages as Anthropic.MessageParam[])[2]
      .content as Anthropic.ToolResultBlockParam[];
    expect(result).toMatchObject({
      is_error: true,
      content: 'No se pudo consultar el catálogo.',
    });
    expect(text).toBe('No pude consultarlo');
  });

  it('CA-7: una entrada que no es un objeto no llega a la herramienta', async () => {
    const { tools, called } = fakeTools();
    const { calls } = await run(
      [
        {
          content: [
            { type: 'tool_use', id: 't1', name: 'search_products', input: 'x' },
          ],
          stop_reason: 'tool_use',
        },
        { content: [], stop_reason: 'end_turn' },
      ],
      tools,
    );
    expect(called).toHaveLength(0);
    const [result] = (calls[1].messages as Anthropic.MessageParam[])[2]
      .content as Anthropic.ToolResultBlockParam[];
    expect(result.is_error).toBe(true);
  });

  it('un resultado marcado como error se envía con is_error', async () => {
    const tools: AgentTools = {
      ...fakeTools().tools,
      call: () =>
        Promise.resolve({ text: 'Producto no encontrado', isError: true }),
    };
    const { calls } = await run(
      [
        { content: [toolUse('t1', 'x')], stop_reason: 'tool_use' },
        { content: [], stop_reason: 'end_turn' },
      ],
      tools,
    );
    const [result] = (calls[1].messages as Anthropic.MessageParam[])[2]
      .content as Anthropic.ToolResultBlockParam[];
    expect(result).toMatchObject({
      is_error: true,
      content: 'Producto no encontrado',
    });
  });

  it('CA-12: detener durante una consulta termina aborted con lo escrito', async () => {
    const controller = new AbortController();
    const { tools } = fakeTools(async () => {
      controller.abort();
      throw new Error('aborted');
    });
    const { result, calls, text } = await run(
      [
        {
          deltas: ['Buscando'],
          content: [toolUse('t1', 'x')],
          stop_reason: 'tool_use',
        },
      ],
      tools,
      { signal: controller.signal },
    );
    expect(result.stopReason).toBe('aborted');
    expect(result.usage?.inputTokens).toBe(100);
    expect(calls).toHaveLength(1);
    expect(text).toBe('Buscando');
  });

  it('CA-12: detener durante la respuesta final también', async () => {
    const controller = new AbortController();
    const { tools } = fakeTools();
    const pending = run(
      [
        { content: [toolUse('t1', 'x')], stop_reason: 'tool_use' },
        { deltas: ['Parte'], content: [], stop_reason: 'end_turn', hang: true },
      ],
      tools,
      { signal: controller.signal },
    );
    await new Promise((r) => setTimeout(r, 10));
    controller.abort();
    const { result, text } = await pending;
    expect(result.stopReason).toBe('aborted');
    expect(text).toBe('Parte');
  });

  it('un rechazo después de una consulta sigue siendo AI_REFUSED', async () => {
    const { tools } = fakeTools();
    await expect(
      run(
        [
          { content: [toolUse('t1', 'x')], stop_reason: 'tool_use' },
          { content: [], stop_reason: 'refusal' },
        ],
        tools,
      ),
    ).rejects.toMatchObject({ code: 'AI_REFUSED' });
  });
});
