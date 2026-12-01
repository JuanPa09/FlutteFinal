import {
  Agent,
  AgentAnalysis,
  AgentStatus,
  AgentType,
  AnalysisStatus,
  DetectedMcpServer,
  Prisma,
  Product,
  Source,
  SourceStatus,
  SourceType,
} from '../generated/prisma/client.js';
import { typeReason } from '../ingestion/analysis/analysis.postprocessor.js';

export interface SourceView {
  id: string;
  type: SourceType;
  status: SourceStatus;
  /** Spec 003: motivo si está Con error (plan 003 §6.5). */
  failureCode: string | null;
  fileName: string | null;
  sizeBytes: number | null;
  url: string | null;
  createdAt: Date;
}

export interface AgentSummary {
  id: string;
  name: string;
  description: string | null;
  status: AgentStatus;
  sourceCount: number;
  updatedAt: Date;
  /** Spec 003: tipo efectivo (null hasta el primer análisis). */
  effectiveType: AgentType | null;
  /** Spec 003: hay fuentes o un análisis en curso (la app consulta mientras sea true). */
  processing: boolean;
}

export interface ProductView {
  id: string;
  name: string;
  /** Con 2 decimales como texto: nunca se pierde precisión en el camino. */
  price: string;
  currency: string | null;
  description: string | null;
  uses: string | null;
  precautions: string | null;
  possibleDuplicate: boolean;
}

export interface McpServerView {
  url: string;
  description: string;
  allowed: boolean;
  rejectionReason: string | null;
}

/** Plan 003 §8. Siempre presente; `status: 'NONE'` cuando aún no hay nada. */
export interface AnalysisView {
  status: 'NONE' | AnalysisStatus | 'READY';
  /** Hay instantánea vigente y otra en camino (CA-16). */
  updating: boolean;
  failureCode: string | null;
  summary: string | null;
  suggestedType: AgentType | null;
  effectiveType: AgentType | null;
  typeOverride: AgentType | null;
  typeReason: string | null;
  detectedCurrency: string | null;
  currency: string | null;
  /** Ventas sin moneda: el admin debe elegirla (CA-21). */
  currencyRequired: boolean;
  productCount: number;
  productsPreview: ProductView[];
  mcpServers: McpServerView[];
  analyzedAt: Date | null;
}

export interface AgentDetail extends AgentSummary {
  createdAt: Date;
  sources: SourceView[];
  analysis: AnalysisView;
}

export const PREVIEW_PRODUCTS = 3;

/** Lo que hace falta cargar para armar el detalle. */
export const detailInclude = {
  sources: { orderBy: { createdAt: 'desc' } },
  currentAnalysis: {
    include: {
      products: { orderBy: { position: 'asc' }, take: PREVIEW_PRODUCTS },
      mcpServers: true,
      _count: { select: { products: true } },
    },
  },
} satisfies Prisma.AgentInclude;

export const summaryInclude = {
  _count: { select: { sources: true } },
  sources: {
    where: { status: { in: ['PENDING', 'PROCESSING'] } },
    select: { id: true },
    take: 1,
  },
  currentAnalysis: { select: { suggestedType: true } },
} satisfies Prisma.AgentInclude;

type AgentWithDetail = Agent & {
  sources: Source[];
  currentAnalysis:
    | (AgentAnalysis & {
        products: Product[];
        mcpServers: DetectedMcpServer[];
        _count: { products: number };
      })
    | null;
};

type AgentWithSummary = Agent & {
  _count: { sources: number };
  sources: { id: string }[];
  currentAnalysis: { suggestedType: AgentType } | null;
};

/** Nunca expone storageKey, mimeType ni el texto extraído (RN-2.7). */
export function toSourceView(source: Source): SourceView {
  return {
    id: source.id,
    type: source.type,
    status: source.status,
    failureCode: source.failureCode,
    fileName: source.fileName,
    sizeBytes: source.sizeBytes,
    url: source.url,
    createdAt: source.createdAt,
  };
}

export function toProductView(product: Product): ProductView {
  return {
    id: product.id,
    name: product.name,
    price: product.price.toFixed(2),
    currency: product.currency,
    description: product.description,
    uses: product.uses,
    precautions: product.precautions,
    possibleDuplicate: product.possibleDuplicate,
  };
}

/** RN-0.1: la anulación solo puede bajar de Ventas a Informativo. */
export function effectiveTypeOf(
  suggested: AgentType | null | undefined,
  override: AgentType | null,
): AgentType | null {
  if (!suggested) return null;
  return override === 'INFORMATIVE' ? 'INFORMATIVE' : suggested;
}

function isProcessing(agent: Agent, hasPendingSources: boolean): boolean {
  return (
    hasPendingSources ||
    agent.analysisStatus === 'PENDING' ||
    agent.analysisStatus === 'RUNNING'
  );
}

export function toSummary(agent: AgentWithSummary): AgentSummary {
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    status: agent.status,
    sourceCount: agent._count.sources,
    updatedAt: agent.updatedAt,
    effectiveType: effectiveTypeOf(
      agent.currentAnalysis?.suggestedType,
      agent.typeOverride,
    ),
    processing: isProcessing(agent, agent.sources.length > 0),
  };
}

export function toAnalysisView(agent: AgentWithDetail): AnalysisView {
  const current = agent.currentAnalysis;
  const status: AnalysisView['status'] =
    agent.analysisStatus ?? (current ? 'READY' : 'NONE');
  const effectiveType = effectiveTypeOf(
    current?.suggestedType,
    agent.typeOverride,
  );
  const currency = agent.currencyOverride ?? current?.detectedCurrency ?? null;
  const productCount = current?._count.products ?? 0;

  return {
    status,
    updating:
      current !== null && (status === 'PENDING' || status === 'RUNNING'),
    failureCode:
      agent.analysisStatus === 'FAILED' ? agent.analysisFailureCode : null,
    summary: current?.summary ?? null,
    suggestedType: current?.suggestedType ?? null,
    effectiveType,
    typeOverride: agent.typeOverride,
    typeReason: current ? typeReason(productCount) : null,
    detectedCurrency: current?.detectedCurrency ?? null,
    currency,
    currencyRequired: effectiveType === 'SALES' && currency === null,
    productCount,
    productsPreview: current?.products.map(toProductView) ?? [],
    mcpServers:
      current?.mcpServers.map((m) => ({
        url: m.url,
        description: m.description,
        allowed: m.allowed,
        rejectionReason: m.rejectionReason,
      })) ?? [],
    analyzedAt: current?.createdAt ?? null,
  };
}

export function toDetail(agent: AgentWithDetail): AgentDetail {
  const pending = agent.sources.some(
    (s) => s.status === 'PENDING' || s.status === 'PROCESSING',
  );
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    status: agent.status,
    sourceCount: agent.sources.length,
    updatedAt: agent.updatedAt,
    effectiveType: effectiveTypeOf(
      agent.currentAnalysis?.suggestedType,
      agent.typeOverride,
    ),
    processing: isProcessing(agent, pending),
    createdAt: agent.createdAt,
    sources: agent.sources.map(toSourceView),
    analysis: toAnalysisView(agent),
  };
}

/** RN-2.3: unicidad sin distinguir mayúsculas. */
export function nameKeyOf(name: string): string {
  return name.trim().toLowerCase();
}
