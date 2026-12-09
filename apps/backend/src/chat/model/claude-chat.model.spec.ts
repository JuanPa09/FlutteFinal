import Anthropic from '@anthropic-ai/sdk';
import { ConfigService } from '@nestjs/config';
import { ChatModelError, ChatRequest } from './chat-model.js';
import { ClaudeChatModel, opaqueUserId } from './claude-chat.model.js';

function message(overrides: Record<string, unknown> = {}) {
  return {
    model: 'claude-opus-5-5',
    stop_reason: 'end_turn',
    stop_details: null,
    content: [{ type: 'text', text: 'Hola' }],
    usage: {
      input_tokens: 1200,
      output_tokens: 30,
      cache_read_input_tokens: 1000,
    },
    ...overrides,
  };
}

/**
 * Cliente simulado: guarda parámetros y opciones, emite los fragmentos por `on('text')` y
 * resuelve (o rechaza) `finalMessage()`.
 */
function fakeClient(result: unknown, deltas: string[] = ['Ho', 'la']) {
  const calls: { params: Record<string, unknown>; options: unknown }[] = [];
  const client = {
    messages: {
      stream: (params: Record<string, unknown>, options: unknown) => {
        calls.push({ params, options });
        let onText: ((delta: string) => void) | undefined;
        return {
          on(event: string, listener: (delta: string) => void) {
            if (event === 'text') onText = listener;
            return this;
          },
          finalMessage: async () => {
            if (result instanceof Error) throw result;
            for (const delta of deltas) onText?.(delta);
            return result;
          },
        };
      },
    },
  };
  return { client: client as unknown as Anthropic, calls };
}

const config = (values: Record<string, unknown> = {}) =>
  ({ get: (key: string) => values[key] }) as ConfigService;

const request: ChatRequest = {
  system: [{ type: 'text', text: 'reglas' }],
  messages: [{ role: 'user', content: '¿precio?' }],
  userId: 'user-123',
};

async function failure(promise: Promise<unknown>) {
  const error = await promise.then(
    () => null,
    (e: unknown) => e,
  );
  expect(error).toBeInstanceOf(ChatModelError);
  return error as ChatModelError;
}

describe('ClaudeChatModel (plan 006 §6.1)', () => {
  it('arma la petición: modelo, effort bajo, caché, metadata y señal', async () => {
    const { client, calls } = fakeClient(message());
    const controller = new AbortController();
    await new ClaudeChatModel(config(), client).streamReply(
      request,
      () => {},
      controller.signal,
    );

    const { params, options } = calls[0];
    expect(params.model).toBe('claude-opus-5-5');
    expect(params.max_tokens).toBe(8192);
    expect(params.thinking).toEqual({ type: 'adaptive', display: 'omitted' });
    expect(params.output_config).toEqual({ effort: 'low' });
    expect(params.cache_control).toEqual({ type: 'ephemeral' });
    expect(params.system).toBe(request.system);
    expect(params.messages).toEqual(request.messages);
    expect(params.tools).toBeUndefined();
    expect(params.metadata).toEqual({ user_id: opaqueUserId('user-123') });
    expect(JSON.stringify(params)).not.toContain('user-123');
    expect(options).toEqual({ signal: controller.signal });
  });

  it('modelo, effort y tokens se configuran por entorno; sin modelo de chat usa ANTHROPIC_MODEL', async () => {
    const { client, calls } = fakeClient(message());
    await new ClaudeChatModel(
      config({
        ANTHROPIC_MODEL: 'claude-sonnet-5-5',
        ANTHROPIC_CHAT_EFFORT: 'medium',
        ANTHROPIC_CHAT_MAX_TOKENS: 2048,
      }),
      client,
    ).streamReply(request, () => {}, new AbortController().signal);
    expect(calls[0].params).toMatchObject({
      model: 'claude-sonnet-5-5',
      max_tokens: 2048,
      output_config: { effort: 'medium' },
    });

    await new ClaudeChatModel(
      config({ ANTHROPIC_MODEL: 'a', ANTHROPIC_CHAT_MODEL: 'b' }),
      client,
    ).streamReply(request, () => {}, new AbortController().signal);
    expect(calls[1].params.model).toBe('b');
  });

  it('entrega los fragmentos en orden y el uso de tokens', async () => {
    const { client } = fakeClient(message());
    const deltas: string[] = [];
    const result = await new ClaudeChatModel(config(), client).streamReply(
      request,
      (d) => deltas.push(d),
      new AbortController().signal,
    );
    expect(deltas).toEqual(['Ho', 'la']);
    expect(result).toEqual({
      stopReason: 'end',
      usage: {
        model: 'claude-opus-5-5',
        inputTokens: 1200,
        outputTokens: 30,
        cacheReadTokens: 1000,
        cacheCreationTokens: 0,
      },
    });
  });

  it('max_tokens: se conserva lo generado', async () => {
    const { client } = fakeClient(message({ stop_reason: 'max_tokens' }));
    const result = await new ClaudeChatModel(config(), client).streamReply(
      request,
      () => {},
      new AbortController().signal,
    );
    expect(result.stopReason).toBe('max_tokens');
  });

  it('refusal → AI_REFUSED', async () => {
    const { client } = fakeClient(
      message({
        stop_reason: 'refusal',
        stop_details: { type: 'refusal', explanation: 'no' },
      }),
    );
    const error = await failure(
      new ClaudeChatModel(config(), client).streamReply(
        request,
        () => {},
        new AbortController().signal,
      ),
    );
    expect(error.code).toBe('AI_REFUSED');
  });

  it('CA-5: detener con la señal devuelve "aborted" sin lanzar', async () => {
    const controller = new AbortController();
    const { client } = fakeClient(new Anthropic.APIUserAbortError());
    controller.abort();
    const model = new ClaudeChatModel(config(), client);
    expect(
      await model.streamReply(request, () => {}, controller.signal),
    ).toEqual({ stopReason: 'aborted', usage: null });

    const { client: client2 } = fakeClient(new Anthropic.APIUserAbortError());
    expect(
      await new ClaudeChatModel(config(), client2).streamReply(
        request,
        () => {},
        new AbortController().signal,
      ),
    ).toEqual({ stopReason: 'aborted', usage: null });
  });

  it.each([
    [
      new Anthropic.AuthenticationError(401, undefined, 'x', new Headers()),
      'AI_NOT_CONFIGURED',
    ],
    [
      new Anthropic.RateLimitError(429, undefined, 'x', new Headers()),
      'AI_UNAVAILABLE',
    ],
    [
      new Anthropic.InternalServerError(529, undefined, 'x', new Headers()),
      'AI_UNAVAILABLE',
    ],
    [new Anthropic.APIConnectionError({ message: 'x' }), 'AI_UNAVAILABLE'],
    [
      new Anthropic.BadRequestError(400, undefined, 'x', new Headers()),
      'AI_ERROR',
    ],
    [new Error('raro'), 'AI_ERROR'],
  ])('CA-7: %s → %s', async (thrown, code) => {
    const { client } = fakeClient(thrown);
    const error = await failure(
      new ClaudeChatModel(config(), client).streamReply(
        request,
        () => {},
        new AbortController().signal,
      ),
    );
    expect(error.code).toBe(code);
  });
});

describe('opaqueUserId', () => {
  it('es estable, de 32 caracteres y no contiene el id', () => {
    expect(opaqueUserId('abc')).toBe(opaqueUserId('abc'));
    expect(opaqueUserId('abc')).toHaveLength(32);
    expect(opaqueUserId('abc')).not.toBe(opaqueUserId('abd'));
  });
});
