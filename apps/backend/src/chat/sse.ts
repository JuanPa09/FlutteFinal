import type { Response } from 'express';

/** Cada cuánto se manda `: ping` para que proxies y la app no corten la conexión (ADR-0008). */
export const SSE_PING_MS = 15_000;

/**
 * Escribe Server-Sent Events sobre una respuesta de Express (plan 006 §4.3).
 * Escribir después de que el cliente se desconectó no hace nada.
 */
export class SseStream {
  private closed = false;
  private readonly ping: NodeJS.Timeout;
  private readonly closeListeners: (() => void)[] = [];

  constructor(
    private readonly res: Response,
    pingMs = SSE_PING_MS,
  ) {
    res.status(200);
    res.setHeader('Content-Type', 'text/event-stream; charset=utf-8');
    res.setHeader('Cache-Control', 'no-cache, no-transform');
    res.setHeader('Connection', 'keep-alive');
    res.setHeader('X-Accel-Buffering', 'no');
    res.flushHeaders();
    this.ping = setInterval(() => this.write(': ping\n\n'), pingMs);
    res.on('close', () => this.markClosed());
  }

  get isClosed(): boolean {
    return this.closed;
  }

  send(event: string, data: unknown): void {
    this.write(`event: ${event}\ndata: ${JSON.stringify(data)}\n\n`);
  }

  /** Se llama una vez cuando el cliente se desconecta o se cierra el stream. */
  onClose(listener: () => void): void {
    if (this.closed) listener();
    else this.closeListeners.push(listener);
  }

  end(): void {
    if (this.closed) return;
    this.res.end();
    this.markClosed();
  }

  private write(chunk: string): void {
    if (!this.closed) this.res.write(chunk);
  }

  private markClosed(): void {
    if (this.closed) return;
    this.closed = true;
    clearInterval(this.ping);
    for (const listener of this.closeListeners.splice(0)) listener();
  }
}
