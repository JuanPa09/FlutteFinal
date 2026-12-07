import type { Prisma } from '../generated/prisma/client.js';
import { effectiveTypeOf } from '../agents/agents.types.js';
import { defaultWelcomeMessage } from '../agents/publication.rules.js';

/**
 * Lo que ve el consumidor (spec 005, CA-19). Cada vista enumera sus campos: nunca se copia
 * un objeto del admin, así las instrucciones, el contacto de respaldo, las fuentes o el
 * análisis no pueden filtrarse por accidente.
 */
export interface CatalogCard {
  id: string;
  name: string;
  description: string | null;
  businessName: string;
  /** Tipo efectivo Ventas (CA-7). */
  takesOrders: boolean;
  avatarVersion: string | null;
  isFavorite: boolean;
}

export interface CatalogAgent extends CatalogCard {
  /** La efectiva: la del admin o la predeterminada (004, CA-2). */
  welcomeMessage: string;
  suggestedQuestions: string[];
}

/**
 * CA-13, CA-14. Siempre las mismas claves; si el agente dejó de estar Publicado, solo se
 * conservan el nombre y el negocio (no se revela nada más de un agente despublicado).
 */
export interface FavoriteItem {
  id: string;
  name: string;
  businessName: string;
  available: boolean;
  description: string | null;
  takesOrders: boolean;
  avatarVersion: string | null;
}

export interface CatalogPage {
  items: CatalogCard[];
  nextCursor: string | null;
}

/** Lo que hace falta cargar para armar una tarjeta o una ficha. */
export const catalogInclude = (consumerId: string) =>
  ({
    owner: { select: { businessName: true } },
    currentAnalysis: { select: { suggestedType: true } },
    favorites: { where: { consumerId }, select: { agentId: true } },
  }) satisfies Prisma.AgentInclude;

type CatalogRow = Prisma.AgentGetPayload<{
  include: ReturnType<typeof catalogInclude>;
}>;

export function toCatalogCard(agent: CatalogRow): CatalogCard {
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    businessName: agent.owner.businessName ?? '',
    takesOrders:
      effectiveTypeOf(
        agent.currentAnalysis?.suggestedType,
        agent.typeOverride,
      ) === 'SALES',
    avatarVersion: agent.avatarVersion,
    isFavorite: agent.favorites.length > 0,
  };
}

export function toCatalogAgent(agent: CatalogRow): CatalogAgent {
  return {
    ...toCatalogCard(agent),
    welcomeMessage: agent.welcomeMessage ?? defaultWelcomeMessage(agent.name),
    suggestedQuestions: agent.suggestedQuestions,
  };
}

type FavoriteAgentRow = Prisma.AgentGetPayload<{
  include: {
    owner: { select: { businessName: true } };
    currentAnalysis: { select: { suggestedType: true } };
  };
}>;

export function toFavoriteItem(agent: FavoriteAgentRow): FavoriteItem {
  const available = agent.status === 'PUBLISHED';
  return {
    id: agent.id,
    name: agent.name,
    businessName: agent.owner.businessName ?? '',
    available,
    description: available ? agent.description : null,
    takesOrders:
      available &&
      effectiveTypeOf(
        agent.currentAnalysis?.suggestedType,
        agent.typeOverride,
      ) === 'SALES',
    avatarVersion: available ? agent.avatarVersion : null,
  };
}
