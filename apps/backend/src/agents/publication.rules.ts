import type {
  AgentStatus,
  AgentType,
  AnalysisStatus,
  SourceStatus,
} from '../generated/prisma/client.js';

/**
 * Reglas de publicación de la spec 004 (plan §4). Funciones puras: se calculan en cada lectura
 * a partir de fuentes, análisis, tipo y moneda, así nunca quedan desactualizadas.
 */

export type RequirementKey = 'DESCRIPTION' | 'KNOWLEDGE' | 'IDLE' | 'CURRENCY';

export type RequirementReason =
  | 'DESCRIPTION_MISSING'
  | 'NO_READY_SOURCES'
  | 'ANALYSIS_FAILED'
  | 'ANALYSIS_MISSING'
  | 'PROCESSING'
  | 'CURRENCY_MISSING';

export type AttentionReason =
  | 'ANALYSIS_FAILED'
  | 'NO_READY_SOURCES'
  | 'CURRENCY_MISSING'
  // Spec 011 (RN-11.7)
  | 'CATALOG_REVIEW'
  | 'NO_PRODUCTS_OFFERED';

export interface Requirement {
  key: RequirementKey;
  met: boolean;
  reason: RequirementReason | null;
}

export interface PublicationView {
  canPublish: boolean;
  requirements: Requirement[];
  /** CA-15: avisos que no bloquean. */
  warnings: {
    failedSources: number;
    pendingMcpServers: number;
    /** Spec 011 (P5): duplicados y conflictos sin resolver; no bloquean. */
    catalogReview: number;
  };
  publishedAt: Date | null;
  /** RN-4.8: solo para un agente Publicado. */
  attention: AttentionReason[];
}

/** Lo que las reglas necesitan saber de un agente. */
export interface PublicationInput {
  status: AgentStatus;
  description: string | null;
  sourceStatuses: SourceStatus[];
  analysisStatus: AnalysisStatus | null;
  /** Hay una instantánea vigente (spec 003). */
  hasSnapshot: boolean;
  effectiveType: AgentType | null;
  currency: string | null;
  /** MCP detectados y permitidos: todos están pendientes de aprobación hasta la spec 010. */
  allowedMcpServers: number;
  publishedAt: Date | null;
  /** Spec 011: resumen del catálogo vigente. */
  catalog?: { offered: number; duplicates: number; conflicts: number };
}

const count = (statuses: SourceStatus[], ...wanted: SourceStatus[]) =>
  statuses.filter((s) => wanted.includes(s)).length;

/** Fuentes en proceso o análisis pendiente o en curso. */
export function isProcessing(
  input: Pick<PublicationInput, 'sourceStatuses' | 'analysisStatus'>,
): boolean {
  return (
    count(input.sourceStatuses, 'PENDING', 'PROCESSING') > 0 ||
    input.analysisStatus === 'PENDING' ||
    input.analysisStatus === 'RUNNING'
  );
}

const requirement = (
  key: RequirementKey,
  reason: RequirementReason | null,
): Requirement => ({ key, met: reason === null, reason });

/** RN-4.4, en el orden en que la app los muestra. */
export function publicationRequirements(
  input: PublicationInput,
): Requirement[] {
  const ready = count(input.sourceStatuses, 'READY');
  const requirements = [
    requirement(
      'DESCRIPTION',
      input.description?.trim() ? null : 'DESCRIPTION_MISSING',
    ),
    requirement(
      'KNOWLEDGE',
      ready === 0
        ? 'NO_READY_SOURCES'
        : input.analysisStatus === 'FAILED'
          ? 'ANALYSIS_FAILED'
          : !input.hasSnapshot
            ? 'ANALYSIS_MISSING'
            : null,
    ),
    requirement('IDLE', isProcessing(input) ? 'PROCESSING' : null),
  ];
  if (input.effectiveType === 'SALES') {
    requirements.push(
      requirement('CURRENCY', input.currency ? null : 'CURRENCY_MISSING'),
    );
  }
  return requirements;
}

/**
 * RN-4.8: un Publicado que quedó en una situación no publicable. No se calcula mientras haya
 * procesamiento en curso, para no mostrar avisos falsos durante "Volver a procesar todo".
 */
export function attentionReasons(input: PublicationInput): AttentionReason[] {
  if (input.status !== 'PUBLISHED' || isProcessing(input)) return [];
  const reasons: AttentionReason[] = [];
  if (input.analysisStatus === 'FAILED') reasons.push('ANALYSIS_FAILED');
  if (count(input.sourceStatuses, 'READY') === 0) {
    reasons.push('NO_READY_SOURCES');
  }
  if (input.effectiveType === 'SALES' && !input.currency) {
    reasons.push('CURRENCY_MISSING');
  }
  if (input.effectiveType === 'SALES' && catalogReview(input) > 0) {
    reasons.push('CATALOG_REVIEW');
  }
  if (input.effectiveType === 'SALES' && input.catalog?.offered === 0) {
    reasons.push('NO_PRODUCTS_OFFERED');
  }
  return reasons;
}

/** Spec 011, P5: lo que el admin tiene que revisar en el catálogo de un agente de Ventas. */
function catalogReview(input: PublicationInput): number {
  if (input.effectiveType !== 'SALES' || !input.catalog) return 0;
  return input.catalog.duplicates + input.catalog.conflicts;
}

export function publicationView(input: PublicationInput): PublicationView {
  const requirements = publicationRequirements(input);
  return {
    canPublish: requirements.every((r) => r.met),
    requirements,
    warnings: {
      failedSources: count(input.sourceStatuses, 'FAILED'),
      pendingMcpServers: input.allowedMcpServers,
      catalogReview: catalogReview(input),
    },
    publishedAt: input.publishedAt,
    attention: attentionReasons(input),
  };
}

/** CA-2: la bienvenida que se usa si el admin no escribió una. */
export function defaultWelcomeMessage(agentName: string): string {
  return `¡Hola! Soy ${agentName}. ¿En qué te puedo ayudar?`;
}
