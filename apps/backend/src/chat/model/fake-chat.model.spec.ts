import { ChatModelError, ChatRequest } from './chat-model.js';
import {
  FAKE_FORMAT_REPLY,
  FakeChatModel,
  fakeReplyText,
} from './fake-chat.model.js';

const request = (text: string): ChatRequest => ({
  system: [
    { type: 'text', text: 'reglas' },
    {
      type: 'text',
      text: 'Datos del asistente:\n- Nombre: Jabones Sofía\n- Negocio: X',
    },
  ],
  messages: [{ role: 'user', content: text }],
  userId: 'u1',
});

async function collect(text: string, signal = new AbortController().signal) {
  const deltas: string[] = [];
  const result = await new FakeChatModel().streamReply(
    request(text),
    (d) => deltas.push(d),
    signal,
  );
  return { text: deltas.join(''), deltas, result };
}

describe('FakeChatModel (plan 006 §6.3)', () => {
  it('responde en varios fragmentos con el nombre del agente y el mensaje', async () => {
    const { text, deltas, result } = await collect('¿Cuánto cuesta?');
    expect(text).toBe(fakeReplyText('Jabones Sofía', '¿Cuánto cuesta?'));
    expect(deltas.length).toBeGreaterThan(3);
    expect(result.stopReason).toBe('end');
  });

  it('[formato] responde con formato básico', async () => {
    expect((await collect('dame [formato]')).text).toBe(FAKE_FORMAT_REPLY);
  });

  it('[falla] → AI_UNAVAILABLE', async () => {
    await expect(collect('hola [falla]')).rejects.toBeInstanceOf(
      ChatModelError,
    );
  });

  it('[lento] se puede detener a mitad', async () => {
    const controller = new AbortController();
    setTimeout(() => controller.abort(), 450);
    const { deltas, result } = await collect('[lento]', controller.signal);
    expect(result).toEqual({ stopReason: 'aborted', usage: null });
    expect(deltas.length).toBeGreaterThan(0);
    expect(deltas.length).toBeLessThan(5);
  });
});
