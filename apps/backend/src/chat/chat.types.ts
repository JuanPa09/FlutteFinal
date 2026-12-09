import { HttpStatus } from '@nestjs/common';
import { effectiveTypeOf } from '../agents/agents.types.js';
import { defaultWelcomeMessage } from '../agents/publication.rules.js';
import { AppException } from '../core/errors/app-exception.js';
import type {
  ChatMessage,
  ChatMessageStatus,
  Prisma,
} from '../generated/prisma/client.js';
import type { AgentPromptInput } from './prompt/agent-prompt.js';
import {
  catalogProductMinimalSelect,
  correctionSelect,
  toCatalogProductInput,
  toCorrectionInput,
} from '../agents/products/catalog.types.js';
import { effectiveCatalog } from '../agents/products/effective-catalog.js';
import {
  proposalInclude,
  ProposalRow,
  ProposalView,
  toProposalView,
} from '../orders/orders.types.js';

/** CA-21: mensajes por página del historial. */
export const MESSAGES_PAGE_SIZE = 30;
/** CA-18: largo del inicio del último mensaje en "Conversaciones". */
export const SNIPPET_LENGTH = 120;
/** RN-6.4, CA-6 */
export const MAX_MESSAGE_CHARS = 2000;

export const ChatErrors = {
  /** CA-22, CA-23: igual si no existe, si es un Borrador o si se eliminó (como 005, CA-11). */
  notAvailable: () =>
    new AppException(
      'NOT_FOUND',
      'Este agente no está disponible por ahora',
      HttpStatus.NOT_FOUND,
    ),
  messageNotFound: () =>
    new AppException(
      'NOT_FOUND',
      'No encontramos ese mensaje',
      HttpStatus.NOT_FOUND,
    ),
  replyInProgress: () =>
    new AppException(
      'REPLY_IN_PROGRESS',
      'Espera a que termine la respuesta anterior',
      HttpStatus.CONFLICT,
    ),
  notRetryable: () =>
    new AppException(
      'REPLY_NOT_RETRYABLE',
      'Esta respuesta ya no se puede reintentar',
      HttpStatus.CONFLICT,
    ),
  dailyLimit: () =>
    new AppException(
      'DAILY_LIMIT_REACHED',
      'Llegaste al límite de mensajes de hoy. Vuelve mañana.',
      HttpStatus.TOO_MANY_REQUESTS,
    ),
  noKnowledge: () =>
    new AppException(
      'NO_KNOWLEDGE',
      'Tu agente todavía no tiene conocimiento. Agrega fuentes y espera a que termine el análisis.',
      HttpStatus.CONFLICT,
    ),
  invalidCursor: () =>
    new AppException(
      'VALIDATION_ERROR',
      'Hay campos con errores',
      HttpStatus.BAD_REQUEST,
      { fields: { before: ['El cursor no es válido'] } },
    ),
};

/** CA-7: lo que ve el consumidor cuando una respuesta falla. */
export function failureMessage(code: string | null): string {
  switch (code) {
    case 'AI_REFUSED':
      return 'El agente no puede responder a ese mensaje.';
    // Spec 012 (CA-5)
    case 'AI_INVALID_REPLY':
      return 'El agente no pudo responder. Intenta de nuevo.';
    default:
      return 'No pudimos generar la respuesta. Inténtalo de nuevo en unos minutos.';
  }
}

// --- Vistas (campos explícitos, CA-28, CA-29) ---

export type MessageStatusView = 'streaming' | 'complete' | 'stopped' | 'failed';

export interface ChatMessageView {
  id: string;
  role: 'user' | 'assistant';
  text: string;
  status: MessageStatusView;
  failure: { code: string; message: string } | null;
  clientMessageId: string | null;
  createdAt: Date;
  /** Spec 008: la propuesta de pedido más reciente de esta respuesta (CA-2, CA-11). */
  proposal: ProposalView | null;
}

export interface ChatAgentView {
  id: string;
  name: string;
  businessName: string;
  description: string | null;
  takesOrders: boolean;
  avatarVersion: string | null;
  welcomeMessage: string;
  suggestedQuestions: string[];
  /** false → solo lectura (CA-22). */
  available: boolean;
}

export interface ChatThreadView {
  agent: ChatAgentView;
  messages: ChatMessageView[];
  /** Para cargar los anteriores (`?before=`); null si no hay más. */
  olderCursor: string | null;
}

export interface ConversationSummary {
  agent: {
    id: string;
    name: string;
    businessName: string;
    avatarVersion: string | null;
    available: boolean;
  };
  lastMessage: {
    role: 'user' | 'assistant';
    text: string;
    createdAt: Date;
  } | null;
}

const STATUS: Record<ChatMessageStatus, MessageStatusView> = {
  STREAMING: 'streaming',
  COMPLETE: 'complete',
  STOPPED: 'stopped',
  FAILED: 'failed',
};

/** Spec 008: para mostrar la tarjeta de la propuesta junto a la respuesta. */
export const messageInclude = {
  proposals: {
    orderBy: { createdAt: 'desc' },
    take: 1,
    include: proposalInclude,
  },
} satisfies Prisma.ChatMessageInclude;

export function toMessageView(
  message: ChatMessage & { proposals?: ProposalRow[] },
): ChatMessageView {
  const failed = message.status === 'FAILED';
  const proposal = failed ? undefined : message.proposals?.[0];
  return {
    id: message.id,
    role: message.role === 'USER' ? 'user' : 'assistant',
    // RN-6.7: el texto de una fallida no se muestra (ni se guarda).
    text: failed ? '' : message.text,
    status: STATUS[message.status],
    failure: failed
      ? {
          code: message.failureCode ?? 'AI_ERROR',
          message: failureMessage(message.failureCode),
        }
      : null,
    clientMessageId: message.role === 'USER' ? message.clientMessageId : null,
    createdAt: message.createdAt,
    proposal: proposal ? toProposalView(proposal) : null,
  };
}

/** Lo que se carga de un agente para el chat: vistas públicas y prompt. */
export const chatAgentInclude = {
  owner: { select: { businessName: true } },
  currentAnalysis: {
    select: { suggestedType: true, detectedCurrency: true, knowledge: true },
  },
} satisfies Prisma.AgentInclude;

export type ChatAgentRow = Prisma.AgentGetPayload<{
  include: typeof chatAgentInclude;
}>;

/**
 * Para armar el prompt: además, el catálogo vigente (011, plan §6.1). Aparte de
 * `chatAgentInclude` para no cargar productos al listar conversaciones.
 */
export const chatPromptInclude = {
  owner: { select: { businessName: true } },
  currentAnalysis: {
    select: {
      suggestedType: true,
      detectedCurrency: true,
      knowledge: true,
      products: { select: catalogProductMinimalSelect },
    },
  },
  productCorrections: { select: correctionSelect },
} satisfies Prisma.AgentInclude;

export type ChatPromptRow = Prisma.AgentGetPayload<{
  include: typeof chatPromptInclude;
}>;

const takesOrders = (agent: ChatAgentRow) =>
  effectiveTypeOf(agent.currentAnalysis?.suggestedType, agent.typeOverride) ===
  'SALES';

/** Si el agente ya no está Publicado, solo se conservan el nombre y el negocio (como 005, CA-14). */
export function toChatAgentView(agent: ChatAgentRow): ChatAgentView {
  const available = agent.status === 'PUBLISHED';
  return {
    id: agent.id,
    name: agent.name,
    businessName: agent.owner.businessName ?? '',
    description: available ? agent.description : null,
    takesOrders: available && takesOrders(agent),
    avatarVersion: available ? agent.avatarVersion : null,
    welcomeMessage:
      (available ? agent.welcomeMessage : null) ??
      defaultWelcomeMessage(agent.name),
    suggestedQuestions: available ? agent.suggestedQuestions : [],
    available,
  };
}

/** RN-6.2: configuración y conocimiento vigentes. null si no tiene análisis completo. */
export function toPromptInput(agent: ChatPromptRow): AgentPromptInput | null {
  const analysis = agent.currentAnalysis;
  if (!analysis) return null;
  const { items } = effectiveCatalog(
    analysis.products.map(toCatalogProductInput),
    agent.productCorrections.map(toCorrectionInput),
  );
  return {
    name: agent.name,
    businessName: agent.owner.businessName ?? '',
    description: agent.description,
    tone: agent.tone,
    extraInstructions: agent.extraInstructions,
    fallbackContact: agent.fallbackContact,
    type: effectiveTypeOf(analysis.suggestedType, agent.typeOverride),
    currency: agent.currencyOverride ?? analysis.detectedCurrency,
    knowledge: analysis.knowledge,
    catalog: items.map(({ name, price, withdrawn }) => ({
      name,
      price,
      withdrawn,
    })),
  };
}
