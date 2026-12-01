import { PdfTranscriber } from '../extraction/extraction.types.js';
import { RawAnalysis } from './analysis.schema.js';

export interface KnowledgeDocument {
  title: string;
  text: string;
}

export interface ModelUsage {
  model: string;
  inputTokens: number;
  outputTokens: number;
}

export interface ModelAnalysis {
  analysis: RawAnalysis;
  usage: ModelUsage;
}

/** Fallos del análisis (plan 003 §7.1). `retryable` decide si se reintenta con espera (§5). */
export type AnalysisFailureCode =
  | 'AI_NOT_CONFIGURED'
  | 'AI_UNAVAILABLE'
  | 'ANALYSIS_REFUSED'
  | 'ANALYSIS_TOO_LARGE'
  | 'ANALYSIS_INVALID'
  | 'ANALYSIS_ERROR';

export class KnowledgeModelError extends Error {
  constructor(
    readonly code: AnalysisFailureCode,
    readonly retryable: boolean,
    detail?: string,
  ) {
    super(detail ?? code);
  }
}

/** Analiza la documentación de un agente y transcribe PDFs escaneados. */
export abstract class KnowledgeModel extends PdfTranscriber {
  abstract analyze(documents: KnowledgeDocument[]): Promise<ModelAnalysis>;
}
