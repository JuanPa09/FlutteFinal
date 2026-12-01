import {
  Agent,
  AgentAnalysis,
  AgentStatus,
  AgentTone,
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
import {
  AttentionReason,
  defaultWelcomeMessage,
  isProcessing,
  PublicationInput,
  PublicationView,
  publicationView,
} from './publication.rules.js';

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
  /** Spec 004: versión de la imagen (null = iniciales, CA-10). */
  avatarVersion: string | null;
  /** Spec 004, RN-4.8: motivos de "Necesita atención" (vacío si no aplica). */
  attention: AttentionReason[];
}

/** Spec 004, RN-4.2. Solo la ve su admin (CA-21). */
export interface AgentConfigView {
  welcomeMessage: string | null;
  /** CA-2: la que se usa si `welcomeMessage` es null. */
  defaultWelcomeMessage: string;
  tone: AgentTone;
  extraInstructions: string | null;
  suggestedQuestions: string[];
  fallbackContact: string | null;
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
  /** Spec 004 */
  config: AgentConfigView;
  publication: PublicationView;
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

/** Hasta 20 fuentes por agente (RN-2.6): leer sus estados es barato (plan 004 §9). */
export const summaryInclude = {
  sources: { select: { status: true } },
  currentAnalysis: { select: { suggestedType: true, detectedCurrency: true } },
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
  sources: { status: SourceStatus }[];
  currentAnalysis: {
    suggestedType: AgentType;
    detectedCurrency: string | null;
  } | null;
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

/** Moneda efectiva: la elegida por el admin o la detectada (CA-21 de la 003). */
function currencyOf(
  agent: Agent,
  current: { detectedCurrency: string | null } | null,
): string | null {
  return agent.currencyOverride ?? current?.detectedCurrency ?? null;
}

function publicationInputOf(
  agent: AgentWithSummary | AgentWithDetail,
  allowedMcpServers: number,
): PublicationInput {
  return {
    status: agent.status,
    description: agent.description,
    sourceStatuses: agent.sources.map((s) => s.status),
    analysisStatus: agent.analysisStatus,
    hasSnapshot: agent.currentAnalysis !== null,
    effectiveType: effectiveTypeOf(
      agent.currentAnalysis?.suggestedType,
      agent.typeOverride,
    ),
    currency: currencyOf(agent, agent.currentAnalysis),
    allowedMcpServers,
    publishedAt: agent.publishedAt,
  };
}

export function toSummary(agent: AgentWithSummary): AgentSummary {
  const input = publicationInputOf(agent, 0);
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    status: agent.status,
    sourceCount: agent.sources.length,
    updatedAt: agent.updatedAt,
    effectiveType: input.effectiveType,
    processing: isProcessing(input),
    avatarVersion: agent.avatarVersion,
    attention: publicationView(input).attention,
  };
}

export function toConfigView(agent: Agent): AgentConfigView {
  return {
    welcomeMessage: agent.welcomeMessage,
    defaultWelcomeMessage: defaultWelcomeMessage(agent.name),
    tone: agent.tone,
    extraInstructions: agent.extraInstructions,
    suggestedQuestions: agent.suggestedQuestions,
    fallbackContact: agent.fallbackContact,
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
  const currency = currencyOf(agent, current);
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
  const allowedMcpServers =
    agent.currentAnalysis?.mcpServers.filter((m) => m.allowed).length ?? 0;
  const input = publicationInputOf(agent, allowedMcpServers);
  const publication = publicationView(input);
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    status: agent.status,
    sourceCount: agent.sources.length,
    updatedAt: agent.updatedAt,
    effectiveType: input.effectiveType,
    processing: isProcessing(input),
    avatarVersion: agent.avatarVersion,
    attention: publication.attention,
    createdAt: agent.createdAt,
    sources: agent.sources.map(toSourceView),
    analysis: toAnalysisView(agent),
    config: toConfigView(agent),
    publication,
  };
}

/** RN-2.3: unicidad sin distinguir mayúsculas. */
export function nameKeyOf(name: string): string {
  return name.trim().toLowerCase();
}
