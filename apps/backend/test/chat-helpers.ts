import type { Server } from 'node:http';
import { AddressInfo } from 'node:net';
import { Injectable } from '@nestjs/common';
import {
  ChatModel,
  ChatReplyResult,
  ChatRequest,
  ReplyActivity,
} from '../src/chat/model/chat-model.js';
import { FakeChatModel } from '../src/chat/model/fake-chat.model.js';
import type { TestContext } from './helpers.js';

export interface SseEvent {
  event: string;
  data: any;
}

/** Separa un cuerpo SSE completo en eventos (ignora los `: ping`). */
export function parseSse(body: string): SseEvent[] {
  return body
    .split('\n\n')
    .map((block) => block.trim())
    .filter((block) => block && !block.startsWith(':'))
    .map((block) => {
      const lines = block.split('\n');
      const event = lines.find((l) => l.startsWith('event: '))!.slice(7);
      const data = lines
        .filter((l) => l.startsWith('data: '))
        .map((l) => l.slice(6))
        .join('\n');
      return { event, data: JSON.parse(data) };
    });
}

/** El modelo falso, registrando cada petición (para ver qué se le manda a Claude). */
@Injectable()
export class RecordingChatModel extends FakeChatModel {
  readonly requests: ChatRequest[] = [];
  /** Cómo terminó cada respuesta, en orden. */
  readonly results: ChatReplyResult[] = [];

  override async streamReply(
    request: ChatRequest,
    onText: (delta: string) => void,
    signal: AbortSignal,
    onActivity?: (activity: ReplyActivity) => void,
  ): Promise<ChatReplyResult> {
    this.requests.push(request);
    const result = await super.streamReply(request, onText, signal, onActivity);
    this.results.push(result);
    return result;
  }

  reset(): void {
    this.requests.length = 0;
    this.results.length = 0;
  }
}

export const recordingModel = new RecordingChatModel();

export const withRecordingModel = {
  customize: (builder: import('@nestjs/testing').TestingModuleBuilder) =>
    builder.overrideProvider(ChatModel).useValue(recordingModel),
};

/** Las rutas con streaming largo se prueban con `fetch` sobre un puerto real. */
export async function baseUrl(ctx: TestContext): Promise<string> {
  const server = ctx.app.getHttpServer() as unknown as Server;
  if (!server.listening) await ctx.app.listen(0);
  const { port } = server.address() as AddressInfo;
  return `http://127.0.0.1:${port}`;
}

/** Cliente SSE incremental: permite esperar eventos y desconectarse a mitad. */
export class SseClient {
  readonly events: SseEvent[] = [];
  status = 0;
  private readonly controller = new AbortController();
  private waiters: (() => void)[] = [];
  finished!: Promise<void>;

  static async open(
    url: string,
    init: { method?: string; token: string; body?: unknown },
  ): Promise<SseClient> {
    const client = new SseClient();
    const res = await fetch(url, {
      method: init.method ?? 'GET',
      headers: {
        Authorization: `Bearer ${init.token}`,
        ...(init.body ? { 'Content-Type': 'application/json' } : {}),
      },
      body: init.body ? JSON.stringify(init.body) : undefined,
      signal: client.controller.signal,
    });
    client.status = res.status;
    client.finished = client.read(res);
    return client;
  }

  /** Espera hasta que llegue un evento que cumpla la condición. */
  async waitFor(
    predicate: (e: SseEvent) => boolean,
    timeoutMs = 10_000,
  ): Promise<SseEvent> {
    const deadline = Date.now() + timeoutMs;
    for (;;) {
      const found = this.events.find(predicate);
      if (found) return found;
      if (Date.now() > deadline) {
        throw new Error(
          `No llegó el evento esperado: ${JSON.stringify(this.events.map((e) => e.event))}`,
        );
      }
      await new Promise<void>((resolve) => {
        this.waiters.push(resolve);
        setTimeout(resolve, 100);
      });
    }
  }

  /** Simula que la app se cierra o pierde la conexión. */
  disconnect(): void {
    this.controller.abort();
  }

  private async read(res: Response): Promise<void> {
    if (!res.body) return;
    const reader = res.body.getReader();
    const decoder = new TextDecoder();
    let buffer = '';
    try {
      for (;;) {
        const { value, done } = await reader.read();
        if (done) break;
        buffer += decoder.decode(value, { stream: true });
        const parts = buffer.split('\n\n');
        buffer = parts.pop() ?? '';
        const text = parts.join('\n\n');
        if (res.headers.get('content-type')?.includes('text/event-stream')) {
          this.events.push(...parseSse(text));
        } else if (text) {
          this.events.push({ event: 'json', data: JSON.parse(text) });
        }
        for (const w of this.waiters.splice(0)) w();
      }
      if (
        buffer.trim() &&
        !res.headers.get('content-type')?.includes('text/event-stream')
      ) {
        this.events.push({ event: 'json', data: JSON.parse(buffer) });
      }
    } catch {
      // desconexión provocada por la prueba
    }
  }
}

/** Espera a que se cumpla una condición en la base (la respuesta sigue en segundo plano). */
export async function eventually<T>(
  check: () => Promise<T | null | undefined | false>,
  timeoutMs = 10_000,
): Promise<T> {
  const deadline = Date.now() + timeoutMs;
  for (;;) {
    const value = await check();
    if (value) return value;
    if (Date.now() > deadline)
      throw new Error('La condición no se cumplió a tiempo');
    await new Promise((r) => setTimeout(r, 100));
  }
}

export const deltasText = (events: SseEvent[]) =>
  events
    .filter((e) => e.event === 'delta' || e.event === 'snapshot')
    .map((e) => e.data.text as string)
    .join('');
