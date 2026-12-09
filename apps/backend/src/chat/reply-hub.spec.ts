import { Logger } from '@nestjs/common';
import type { MockInstance } from 'vitest';
import { ChatModelError, ChatReplyResult } from './model/chat-model.js';
import {
  ReplyEvent,
  ReplyHub,
  ReplyOutcome,
  ReplyProducer,
} from './reply-hub.js';

/** Productor controlable: emite fragmentos a pedido y termina cuando se le indica. */
function controllable() {
  let emit!: (delta: string) => void;
  let activity!: (a: 'searching' | 'writing') => void;
  let signal!: AbortSignal;
  let finish!: (result: ChatReplyResult) => void;
  let fail!: (error: unknown) => void;
  const produce: ReplyProducer = (onText, s, onActivity) => {
    emit = onText;
    activity = onActivity;
    signal = s;
    return new Promise<ChatReplyResult>((resolve, reject) => {
      finish = resolve;
      fail = reject;
      s.addEventListener('abort', () =>
        resolve({ stopReason: 'aborted', usage: null }),
      );
    });
  };
  return {
    produce,
    emit: (d: string) => emit(d),
    activity: (a: 'searching' | 'writing') => activity(a),
    signal: () => signal,
    finish: (r: ChatReplyResult = { stopReason: 'end', usage: null }) =>
      finish(r),
    fail: (e: unknown) => fail(e),
  };
}

const flush = () => new Promise((r) => setImmediate(r));

const info = { kind: 'chat' as const, agentId: 'a1' };

describe('ReplyHub (ADR-0008)', () => {
  let hub: ReplyHub;
  let persisted: ReplyOutcome[];
  const persist = (outcome: ReplyOutcome) => {
    persisted.push(outcome);
    return Promise.resolve({ saved: outcome.status });
  };

  beforeEach(() => {
    hub = new ReplyHub();
    persisted = [];
  });

  it('spec 007: reparte la actividad sin repetirla y la informa al reanudar', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    const events: ReplyEvent<unknown>[] = [];
    hub.subscribe('r1', (e) => events.push(e));
    p.activity('searching');
    p.activity('searching');
    expect(hub.subscribe('r1', () => {})!.activity).toBe('searching');
    p.activity('writing');
    p.activity('searching');
    // Un fragmento de texto vuelve a "escribiendo" sin evento aparte.
    p.emit('Hola');
    expect(hub.subscribe('r1', () => {})!.activity).toBe('writing');
    expect(events).toEqual([
      { type: 'activity', activity: 'searching' },
      { type: 'activity', activity: 'writing' },
      { type: 'activity', activity: 'searching' },
      { type: 'delta', text: 'Hola' },
    ]);
    p.finish();
    await flush();
  });

  it('reparte los fragmentos y guarda una vez al terminar', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    const a: ReplyEvent<unknown>[] = [];
    const b: ReplyEvent<unknown>[] = [];
    hub.subscribe('r1', (e) => a.push(e));
    p.emit('Ho');
    hub.subscribe('r1', (e) => b.push(e));
    p.emit('la');
    p.finish();
    await flush();

    expect(a.map((e) => e.type)).toEqual(['delta', 'delta', 'end']);
    expect(b.map((e) => e.type)).toEqual(['delta', 'end']);
    expect(persisted).toEqual([
      { status: 'COMPLETE', text: 'Hola', usage: null },
    ]);
    expect(a.at(-1)).toMatchObject({
      type: 'end',
      result: { saved: 'COMPLETE' },
    });
    expect(hub.isLive('r1')).toBe(false);
  });

  it('CA-8: suscribirse a mitad devuelve lo acumulado', () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    p.emit('Hola, ');
    p.emit('¿qué ');
    expect(hub.subscribe('r1', () => {})?.snapshot).toBe('Hola, ¿qué ');
  });

  it('CA-8: desuscribirse (desconexión) no detiene la respuesta', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    const sub = hub.subscribe('r1', () => {});
    sub!.unsubscribe();
    expect(p.signal().aborted).toBe(false);
    p.emit('sigue');
    p.finish();
    await flush();
    expect(persisted).toEqual([
      { status: 'COMPLETE', text: 'sigue', usage: null },
    ]);
  });

  it('CA-5: detener guarda lo escrito como STOPPED y espera a que se guarde', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    p.emit('Mitad');
    expect(await hub.stop('r1')).toBe(true);
    expect(p.signal().aborted).toBe(true);
    expect(persisted).toEqual([
      { status: 'STOPPED', text: 'Mitad', usage: null },
    ]);
    expect(await hub.stop('r1')).toBe(false);
  });

  it('los fragmentos que llegan después de detener no se agregan', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    p.emit('x');
    const stopping = hub.stop('r1');
    p.emit('y');
    await stopping;
    expect(persisted[0]).toMatchObject({ text: 'x' });
  });

  it('RN-6.7: si falla, se guarda FAILED con el código y sin texto', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    const events: ReplyEvent<unknown>[] = [];
    hub.subscribe('r1', (e) => events.push(e));
    p.emit('parcial');
    p.fail(new ChatModelError('AI_UNAVAILABLE'));
    await flush();
    expect(persisted).toEqual([
      { status: 'FAILED', failureCode: 'AI_UNAVAILABLE' },
    ]);
    expect(events.at(-1)).toMatchObject({
      type: 'end',
      outcome: { status: 'FAILED' },
    });
  });

  it('un error inesperado cuenta como AI_ERROR', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    p.fail(new TypeError('x'));
    await flush();
    expect(persisted).toEqual([{ status: 'FAILED', failureCode: 'AI_ERROR' }]);
  });

  it('un suscriptor que lanza no afecta a los demás ni a la respuesta', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    hub.subscribe('r1', () => {
      throw new Error('conexión cerrada');
    });
    const ok: string[] = [];
    hub.subscribe('r1', (e) => ok.push(e.type));
    p.emit('x');
    p.finish();
    await flush();
    expect(ok).toEqual(['delta', 'end']);
    expect(persisted).toHaveLength(1);
  });

  it('no se puede iniciar dos veces la misma respuesta; sin respuesta, subscribe es null', () => {
    const p = controllable();
    hub.start('r1', p.produce, persist, info);
    expect(() => hub.start('r1', p.produce, persist, info)).toThrow();
    expect(hub.subscribe('otra', () => {})).toBeNull();
  });

  it('al apagar detiene y guarda todo lo que está en curso', async () => {
    const a = controllable();
    const b = controllable();
    hub.start('a', a.produce, persist, info);
    hub.start('b', b.produce, persist, info);
    await hub.onModuleDestroy();
    expect(persisted.map((o) => o.status)).toEqual(['STOPPED', 'STOPPED']);
  });

  describe('spec 012: marcas internas del modelo', () => {
    const usage = (n: number) => ({
      model: 'm',
      inputTokens: n,
      outputTokens: n,
      cacheReadTokens: n,
      cacheCreationTokens: n,
    });
    let warn: MockInstance<Logger['warn']>;
    let calls: number;
    let events: ReplyEvent<unknown>[];

    beforeEach(() => {
      warn = vi.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});
      calls = 0;
      events = [];
    });
    afterEach(() => warn.mockRestore());

    /** Un productor que responde con los fragmentos de cada intento, en orden. */
    const scripted =
      (
        attempts: string[][],
        extra: { proposal?: boolean; usage?: boolean } = {},
      ): ReplyProducer =>
      async (onText, _signal, _activity, onProposal) => {
        const chunks = attempts[calls++] ?? [];
        await Promise.resolve(); // después de que el test se suscribe
        chunks.forEach(onText);
        if (extra.proposal) onProposal({ id: 'p1' } as never);
        return {
          stopReason: 'end' as const,
          usage: extra.usage ? usage(calls) : null,
        };
      };

    const run = async (produce: ReplyProducer) => {
      hub.start('r1', produce, persist, { kind: 'test', agentId: 'a9' });
      hub.subscribe('r1', (e) => events.push(e));
      await flush();
      await flush();
    };
    const deltas = () =>
      events
        .filter((e) => e.type === 'delta')
        .map((e) => (e as { text: string }).text)
        .join('');
    interface Logged {
      action: string;
      attempt: number;
      marks: string[];
    }
    const logged = (): Logged[] =>
      warn.mock.calls.map((c) => JSON.parse(c[0] as string) as Logged);

    it('CA-1, CA-2: quita la marca, conserva el texto y lo registra', async () => {
      await run(
        scripted([
          ['antml:reas', 'oning_effort=5\n\n', 'Hola, ¿en qué te ayudo?'],
        ]),
      );
      expect(calls).toBe(1);
      expect(deltas()).toBe('Hola, ¿en qué te ayudo?');
      expect(persisted).toEqual([
        { status: 'COMPLETE', text: 'Hola, ¿en qué te ayudo?', usage: null },
      ]);
      expect(logged()).toEqual([
        {
          event: 'reply_control_marks',
          replyId: 'r1',
          kind: 'test',
          agentId: 'a9',
          marks: ['antml:reasoning_effort=5'],
          attempt: 1,
          action: 'cleaned',
        },
      ]);
    });

    it('CA-4: si solo trae basura, reintenta una vez sin mostrarla; suma el uso', async () => {
      await run(
        scripted([['antml:reasoning_effort=5', '\n\n'], ['Hola.']], {
          usage: true,
        }),
      );
      expect(calls).toBe(2);
      expect(deltas()).toBe('Hola.');
      expect(persisted).toEqual([
        {
          status: 'COMPLETE',
          text: 'Hola.',
          usage: {
            model: 'm',
            inputTokens: 3,
            outputTokens: 3,
            cacheReadTokens: 3,
            cacheCreationTokens: 3,
          },
        },
      ]);
      expect(logged().map((l) => l.action)).toEqual(['retried']);
    });

    it('CA-5, RN-12.2: dos veces basura → AI_INVALID_REPLY, sin un tercer intento', async () => {
      await run(
        scripted([
          ['antml:reasoning_effort=5'],
          ['  ', 'antml:x', '\n'],
          ['no debería llamarse'],
        ]),
      );
      expect(calls).toBe(2);
      expect(deltas()).toBe('');
      expect(persisted).toEqual([
        { status: 'FAILED', failureCode: 'AI_INVALID_REPLY' },
      ]);
      expect(logged().map((l) => [l.attempt, l.action])).toEqual([
        [1, 'retried'],
        [2, 'failed'],
      ]);
    });

    it('CA-4: una respuesta vacía, sin marcas, también se reintenta', async () => {
      await run(scripted([[' \n '], ['Listo.']]));
      expect(calls).toBe(2);
      expect(persisted[0]).toMatchObject({
        status: 'COMPLETE',
        text: 'Listo.',
      });
      expect(logged()[0]).toMatchObject({ marks: [], action: 'retried' });
    });

    it('CA-6: con propuesta y sin texto no se reintenta', async () => {
      await run(scripted([['antml:x=1']], { proposal: true }));
      expect(calls).toBe(1);
      expect(persisted).toEqual([
        { status: 'COMPLETE', text: '', usage: null },
      ]);
    });

    it('CA-7: detener durante el reintento guarda STOPPED sin texto', async () => {
      const second = controllable();
      const produce: ReplyProducer = (...args) =>
        ++calls === 1
          ? (args[0]('antml:reasoning_effort=5'),
            Promise.resolve({ stopReason: 'end' as const, usage: null }))
          : second.produce(...args);
      hub.start('r1', produce, persist, info);
      await flush();
      expect(calls).toBe(2);
      await hub.stop('r1');
      expect(persisted).toEqual([{ status: 'STOPPED', text: '', usage: null }]);
    });

    it('CA-8: el registro no lleva el texto de la respuesta', async () => {
      await run(scripted([['Tu pedido antml:x=1 está listo.']]));
      const line = warn.mock.calls[0][0] as string;
      expect(line).not.toContain('pedido');
      expect(line).not.toContain('listo');
      expect(JSON.parse(line).marks).toEqual(['antml:x=1']);
    });
  });
});
