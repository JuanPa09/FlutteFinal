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
    hub.start('r1', p.produce, persist);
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
    hub.start('r1', p.produce, persist);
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
    hub.start('r1', p.produce, persist);
    p.emit('Hola, ');
    p.emit('¿qué ');
    expect(hub.subscribe('r1', () => {})?.snapshot).toBe('Hola, ¿qué ');
  });

  it('CA-8: desuscribirse (desconexión) no detiene la respuesta', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist);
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
    hub.start('r1', p.produce, persist);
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
    hub.start('r1', p.produce, persist);
    p.emit('a');
    const stopping = hub.stop('r1');
    p.emit('b');
    await stopping;
    expect(persisted[0]).toMatchObject({ text: 'a' });
  });

  it('RN-6.7: si falla, se guarda FAILED con el código y sin texto', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist);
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
    hub.start('r1', p.produce, persist);
    p.fail(new TypeError('x'));
    await flush();
    expect(persisted).toEqual([{ status: 'FAILED', failureCode: 'AI_ERROR' }]);
  });

  it('un suscriptor que lanza no afecta a los demás ni a la respuesta', async () => {
    const p = controllable();
    hub.start('r1', p.produce, persist);
    hub.subscribe('r1', () => {
      throw new Error('conexión cerrada');
    });
    const ok: string[] = [];
    hub.subscribe('r1', (e) => ok.push(e.type));
    p.emit('a');
    p.finish();
    await flush();
    expect(ok).toEqual(['delta', 'end']);
    expect(persisted).toHaveLength(1);
  });

  it('no se puede iniciar dos veces la misma respuesta; sin respuesta, subscribe es null', () => {
    const p = controllable();
    hub.start('r1', p.produce, persist);
    expect(() => hub.start('r1', p.produce, persist)).toThrow();
    expect(hub.subscribe('otra', () => {})).toBeNull();
  });

  it('al apagar detiene y guarda todo lo que está en curso', async () => {
    const a = controllable();
    const b = controllable();
    hub.start('a', a.produce, persist);
    hub.start('b', b.produce, persist);
    await hub.onModuleDestroy();
    expect(persisted.map((o) => o.status)).toEqual(['STOPPED', 'STOPPED']);
  });
});
