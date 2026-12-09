import { Injectable, Logger, OnModuleDestroy } from '@nestjs/common';
import {
  ChatFailureCode,
  ChatModelError,
  ChatReplyResult,
  ChatUsageReport,
  ReplyActivity,
} from './model/chat-model.js';
import type { ProposalView } from '../orders/orders.types.js';
import { ControlMarkFilter, stripControlMarks } from './control-marks.js';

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

/** Spec 012 (CA-8): de dónde es la respuesta, solo para el registro. */
export interface ReplyInfo {
  kind: 'chat' | 'test';
  agentId: string;
}

/** Spec 012 (RN-12.2): un solo reintento automático si la respuesta salió vacía. */
export const MAX_REPLY_ATTEMPTS = 2;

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
    info: ReplyInfo,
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
    reply.finished = this.run(id, reply, produce, persist, info);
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
    info: ReplyInfo,
  ): Promise<void> {
    let outcome: ReplyOutcome;
    try {
      outcome = await this.produceClean(id, reply, produce, info);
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

  /**
   * Spec 012: cada intento pasa por un filtro nuevo, así una marca interna del modelo nunca
   * llega a los suscriptores (CA-1). Si el texto limpio queda vacío y no hubo propuesta, se
   * reintenta una vez (CA-4); si vuelve a pasar, falla con AI_INVALID_REPLY (CA-5).
   */
  private async produceClean(
    id: string,
    reply: LiveReply,
    produce: ReplyProducer,
    info: ReplyInfo,
  ): Promise<ReplyOutcome> {
    const signal = reply.controller.signal;
    let usage: ChatUsageReport | null = null;
    for (let attempt = 1; ; attempt++) {
      const filter = new ControlMarkFilter();
      let raw = '';
      const show = (text: string) => {
        if (!text || signal.aborted) return;
        reply.text += text;
        reply.activity = 'writing';
        this.emit(reply, { type: 'delta', text });
      };
      const result = await produce(
        (delta) => {
          if (signal.aborted) return;
          raw += delta;
          show(filter.push(delta));
        },
        signal,
        (activity) => {
          if (signal.aborted || reply.activity === activity) return;
          reply.activity = activity;
          this.emit(reply, { type: 'activity', activity });
        },
        (proposal) => {
          if (signal.aborted) return;
          reply.proposal = proposal;
          this.emit(reply, { type: 'proposal', proposal });
        },
      );
      usage = addUsage(usage, result.usage);

      // CA-7: detenida, queda lo que ya se mostró (limpio).
      if (result.stopReason === 'aborted' || signal.aborted) {
        return { status: 'STOPPED', text: reply.text.trimEnd(), usage };
      }
      show(filter.flush());
      const clean = stripControlMarks(raw);
      // CA-4, CA-6: una respuesta con propuesta nunca se reintenta (la tarjeta es la respuesta).
      const empty = !clean.text.trim() && !reply.proposal;
      if (!empty) {
        if (clean.marks.length > 0) {
          this.logMarks(id, info, clean.marks, attempt, 'cleaned');
        }
        return { status: 'COMPLETE', text: clean.text, usage };
      }
      if (attempt >= MAX_REPLY_ATTEMPTS) {
        this.logMarks(id, info, clean.marks, attempt, 'failed');
        throw new ChatModelError(
          'AI_INVALID_REPLY',
          'La respuesta salió vacía después de quitar las marcas internas',
        );
      }
      this.logMarks(id, info, clean.marks, attempt, 'retried');
      // El consumidor solo ve que el agente sigue escribiendo.
      reply.text = '';
    }
  }

  /** Spec 012 (CA-8): sin el texto del consumidor ni de la respuesta. */
  private logMarks(
    replyId: string,
    info: ReplyInfo,
    marks: string[],
    attempt: number,
    action: 'cleaned' | 'retried' | 'failed',
  ): void {
    this.logger.warn(
      JSON.stringify({
        event: 'reply_control_marks',
        replyId,
        kind: info.kind,
        agentId: info.agentId,
        marks,
        attempt,
        action,
      }),
    );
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

/** Spec 012: el costo real suma los dos intentos. */
function addUsage(
  total: ChatUsageReport | null,
  next: ChatUsageReport | null,
): ChatUsageReport | null {
  if (!total) return next;
  if (!next) return total;
  return {
    model: next.model,
    inputTokens: total.inputTokens + next.inputTokens,
    outputTokens: total.outputTokens + next.outputTokens,
    cacheReadTokens: total.cacheReadTokens + next.cacheReadTokens,
    cacheCreationTokens:
      (total.cacheCreationTokens ?? 0) + (next.cacheCreationTokens ?? 0),
  };
}
