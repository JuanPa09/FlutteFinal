import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

/** Límites y tiempos de la ingesta (plan 003 §5, §6.4). Provider propio para poder cambiarlos en tests. */
@Injectable()
export class IngestionSettings {
  readonly workerEnabled: boolean;
  readonly pollMs: number;
  readonly concurrency: number;
  readonly analysisDebounceMs: number;
  readonly maxKnowledgeChars: number;
  /** Arrendamiento de una fuente en proceso: si vence, otro proceso la retoma. */
  readonly sourceLeaseMs = 5 * 60_000;
  /** Arrendamiento de un análisis en curso. */
  readonly analysisLeaseMs = 10 * 60_000;
  /** Esperas antes de reintentar un análisis por fallo transitorio de la IA (plan 003 §5). */
  readonly analysisBackoffMs = [30_000, 2 * 60_000, 10 * 60_000];

  constructor(config: ConfigService) {
    this.workerEnabled =
      config.get<boolean>('INGESTION_WORKER_ENABLED') ?? true;
    this.pollMs = config.get<number>('INGESTION_POLL_MS') ?? 2000;
    this.concurrency = config.get<number>('INGESTION_CONCURRENCY') ?? 2;
    this.analysisDebounceMs =
      config.get<number>('ANALYSIS_DEBOUNCE_MS') ?? 3000;
    this.maxKnowledgeChars =
      config.get<number>('MAX_KNOWLEDGE_CHARS') ?? 1_500_000;
  }
}
