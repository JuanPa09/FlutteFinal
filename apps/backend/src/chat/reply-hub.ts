import { Injectable, Logger, OnModuleDestroy } from '@nestjs/common';
import {
  ChatFailureCode,
  ChatModelError,
  ChatReplyResult,
  ChatUsageReport,
  ReplyActivity,
} from './model/chat-model.js';
import type { ProposalView } from '../orders/orders.types.js';

/** Cómo terminó una respuesta, antes de guardarla. */
export type ReplyOutcome =
  | {
      status: 'COMPLETE' | 'STOPPED';
      text: string;
      usage: ChatUsageReport | null;
    }
  /** RN-6.7: el texto de una respuesta fallida no se guarda. */
  | { status: 'FAILED'; failureCode: ChatFailureCode };

export type ReplyEvent<T> =
  | { type: 'delta'; text: string }
  /** Spec 007, CA-9: consulta el catálogo o vuelve a escribir. */
  | { type: 'activity'; activity: ReplyActivity }
  /** Spec 008, CA-2: el agente armó una propuesta de pedido. */
  | { type: 'proposal'; proposal: ProposalView }
  /** Ya guardada: `result` es lo que devolvió `persist`. */
  | { type: 'end'; outcome: ReplyOutcome; result: T };

export type ReplyListener<T> = (event: ReplyEvent<T>) => void;

export type ReplyProducer = (
  onText: (delta: string) => void,
  signal: AbortSignal,
  onActivity: (activity: ReplyActivity) => void,
  onProposal: (proposal: ProposalView) => void,
) => Promise<ChatReplyResult>;

interface LiveReply {
  text: string;
  /** Spec 007: 'searching' mientras consulta el catálogo; se informa al reanudar. */
  activity: ReplyActivity;
  /** Spec 008: la última propuesta de esta respuesta; se informa al reanudar. */
  proposal: ProposalView | null;
  listeners: Set<ReplyListener<unknown>>;
  controller: AbortController;
  finished: Promise<void>;
}

/**
 * Dueño de las respuestas en curso (ADR-0008): las ejecuta hasta el final aunque nadie las
 * escuche, las guarda una sola vez y reparte los fragmentos a quien se suscriba. Desconectarse
 * no detiene una respuesta (CA-8); `stop` sí (CA-5).
 */
@Injectable()
export class ReplyHub implements OnModuleDestroy {
  private readonly logger = new Logger(ReplyHub.name);
  private readonly live = new Map<string, LiveReply>();

  /**
   * Empieza una respuesta. `persist` se llama exactamente una vez con el resultado y lo que
   * devuelva se entrega a los suscriptores en el evento `end`.
   */
  start<T>(
    id: string,
    produce: ReplyProducer,
    persist: (outcome: ReplyOutcome) => Promise<T>,
  ): void {
    if (this.live.has(id))
      throw new Error(`La respuesta ${id} ya está en curso`);
    const reply: LiveReply = {
      text: '',
      activity: 'writing',
      proposal: null,
      listeners: new Set(),
      controller: new AbortController(),
      finished: Promise.resolve(),
    };
    this.live.set(id, reply);
    reply.finished = this.run(id, reply, produce, persist);
  }

  /**
   * Se suscribe a una respuesta en curso. Devuelve el texto acumulado y la actividad actual
   * (para reanudar, CA-8 y spec 007) o null si no está en curso.
   */
  subscribe<T>(
    id: string,
    listener: ReplyListener<T>,
  ): {
    snapshot: string;
    activity: ReplyActivity;
    proposal: ProposalView | null;
    unsubscribe: () => void;
  } | null {
    const reply = this.live.get(id);
    if (!reply) return null;
    const typed = listener as ReplyListener<unknown>;
    reply.listeners.add(typed);
    return {
      snapshot: reply.text,
      activity: reply.activity,
      proposal: reply.proposal,
      unsubscribe: () => reply.listeners.delete(typed),
    };
  }

  isLive(id: string): boolean {
    return this.live.has(id);
  }

  /** CA-5: detiene y espera a que se guarde. Devuelve false si no estaba en curso. */
  async stop(id: string): Promise<boolean> {
    const reply = this.live.get(id);
    if (!reply) return false;
    reply.controller.abort();
    await reply.finished;
    return true;
  }

  /** Al apagar el servidor: se detienen y se guardan las respuestas en curso. */
  async onModuleDestroy(): Promise<void> {
    await Promise.all([...this.live.keys()].map((id) => this.stop(id)));
  }

  private async run<T>(
    id: string,
    reply: LiveReply,
    produce: ReplyProducer,
    persist: (outcome: ReplyOutcome) => Promise<T>,
  ): Promise<void> {
    let outcome: ReplyOutcome;
    try {
      const result = await produce(
        (delta) => {
          if (reply.controller.signal.aborted) return;
          reply.text += delta;
          reply.activity = 'writing';
          this.emit(reply, { type: 'delta', text: delta });
        },
        reply.controller.signal,
        (activity) => {
          if (reply.controller.signal.aborted || reply.activity === activity)
            return;
          reply.activity = activity;
          this.emit(reply, { type: 'activity', activity });
        },
        (proposal) => {
          if (reply.controller.signal.aborted) return;
          reply.proposal = proposal;
          this.emit(reply, { type: 'proposal', proposal });
        },
      );
      outcome = {
        status: result.stopReason === 'aborted' ? 'STOPPED' : 'COMPLETE',
        text: reply.text,
        usage: result.usage,
      };
    } catch (error) {
      if (!(error instanceof ChatModelError)) {
        this.logger.error(
          `Fallo inesperado en la respuesta ${id}`,
          error as Error,
        );
      }
      outcome = {
        status: 'FAILED',
        failureCode: error instanceof ChatModelError ? error.code : 'AI_ERROR',
      };
    }

    try {
      const result = await persist(outcome);
      this.emit(reply, { type: 'end', outcome, result });
    } catch (error) {
      this.logger.error(
        `No se pudo guardar la respuesta ${id}`,
        error as Error,
      );
      this.emit(reply, {
        type: 'end',
        outcome: { status: 'FAILED', failureCode: 'AI_ERROR' },
        result: null,
      });
    } finally {
      this.live.delete(id);
    }
  }

  private emit(reply: LiveReply, event: ReplyEvent<unknown>): void {
    for (const listener of reply.listeners) {
      try {
        listener(event);
      } catch (error) {
        // Un suscriptor roto (p. ej. una conexión cerrada) no afecta a los demás.
        this.logger.warn(`Suscriptor con error: ${(error as Error).message}`);
      }
    }
  }
}
