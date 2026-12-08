import { EventEmitter } from 'node:events';
import type { Response } from 'express';
import { SseStream } from './sse.js';

/** Respuesta de Express mínima: registra cabeceras y lo escrito. */
function fakeResponse() {
  const emitter = new EventEmitter();
  const state = {
    status: 0,
    headers: {} as Record<string, string>,
    chunks: [] as string[],
    ended: false,
    flushed: false,
  };
  const res = Object.assign(emitter, {
    status: (code: number) => ((state.status = code), res),
    setHeader: (k: string, v: string) => void (state.headers[k] = v),
    flushHeaders: () => void (state.flushed = true),
    write: (chunk: string) => (state.chunks.push(chunk), true),
    end: () => void (state.ended = true),
  });
  return { res: res as unknown as Response, state, emitter };
}

describe('SseStream (plan 006 §4.3)', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('envía cabeceras de SSE sin búfer', () => {
    const { res, state } = fakeResponse();
    new SseStream(res).end();
    expect(state.status).toBe(200);
    expect(state.flushed).toBe(true);
    expect(state.headers['Content-Type']).toContain('text/event-stream');
    expect(state.headers['Cache-Control']).toContain('no-cache');
    expect(state.headers['X-Accel-Buffering']).toBe('no');
  });

  it('escribe eventos con nombre y JSON', () => {
    const { res, state } = fakeResponse();
    const sse = new SseStream(res);
    sse.send('delta', { text: 'Hola\n"mundo"' });
    expect(state.chunks).toEqual([
      'event: delta\ndata: {"text":"Hola\\n\\"mundo\\""}\n\n',
    ]);
    sse.end();
  });

  it('manda pings periódicos hasta que se cierra', () => {
    const { res, state } = fakeResponse();
    const sse = new SseStream(res, 1000);
    vi.advanceTimersByTime(2500);
    expect(state.chunks).toEqual([': ping\n\n', ': ping\n\n']);
    sse.end();
    vi.advanceTimersByTime(5000);
    expect(state.chunks).toHaveLength(2);
    expect(state.ended).toBe(true);
  });

  it('si el cliente se desconecta: avisa una vez y deja de escribir', () => {
    const { res, state, emitter } = fakeResponse();
    const sse = new SseStream(res);
    const closed = vi.fn();
    sse.onClose(closed);
    emitter.emit('close');
    emitter.emit('close');
    sse.send('delta', { text: 'x' });
    expect(closed).toHaveBeenCalledTimes(1);
    expect(state.chunks).toHaveLength(0);
    expect(sse.isClosed).toBe(true);

    const late = vi.fn();
    sse.onClose(late);
    expect(late).toHaveBeenCalledTimes(1);
  });
});
