import type { AgentType } from '../src/generated/prisma/client.js';
import type { PrismaService } from '../src/core/prisma/prisma.service.js';

export interface SeedAgent {
  name: string;
  description?: string | null;
  /** Tipo sugerido por el análisis. */
  suggestedType?: AgentType;
  typeOverride?: AgentType | null;
  status?: 'DRAFT' | 'PUBLISHED';
  publishedAt?: Date;
  welcomeMessage?: string | null;
  suggestedQuestions?: string[];
  extraInstructions?: string | null;
  fallbackContact?: string | null;
  /** Spec 011: productos del análisis, en orden ("45.00"). Con productos, el tipo sugerido es Ventas. */
  products?: { name: string; price: string }[];
  detectedCurrency?: string | null;
}

/**
 * Crea un agente ya analizado y (por defecto) Publicado, directo en la base: el catálogo
 * no depende de cómo se llegó ahí (eso lo prueban las specs 003 y 004).
 */
export async function seedAgent(
  prisma: PrismaService,
  ownerEmail: string,
  agent: SeedAgent,
): Promise<string> {
  const owner = await prisma.user.findUniqueOrThrow({
    where: { email: ownerEmail },
  });
  const status = agent.status ?? 'PUBLISHED';
  const created = await prisma.agent.create({
    data: {
      ownerId: owner.id,
      name: agent.name,
      nameKey: agent.name.trim().toLowerCase(),
      description:
        agent.description === undefined
          ? `Descripción de ${agent.name}`
          : agent.description,
      status,
      publishedAt:
        status === 'PUBLISHED' ? (agent.publishedAt ?? new Date()) : null,
      typeOverride: agent.typeOverride ?? null,
      welcomeMessage: agent.welcomeMessage ?? null,
      suggestedQuestions: agent.suggestedQuestions ?? [],
      extraInstructions: agent.extraInstructions ?? null,
      fallbackContact: agent.fallbackContact ?? null,
    },
  });
  const analysis = await prisma.agentAnalysis.create({
    data: {
      agentId: created.id,
      summary: 'Resumen',
      suggestedType:
        agent.suggestedType ??
        (agent.products?.length ? 'SALES' : 'INFORMATIVE'),
      detectedCurrency: agent.detectedCurrency ?? null,
      knowledge: 'Conocimiento secreto del agente',
      knowledgeChars: 31,
      sourceIds: [],
      model: 'fake',
      inputTokens: 0,
      outputTokens: 0,
      products: {
        create: (agent.products ?? []).map((product, position) => ({
          ...product,
          position,
        })),
      },
    },
  });
  await prisma.agent.update({
    where: { id: created.id },
    data: { currentAnalysisId: analysis.id },
  });
  return created.id;
}

/** Fechas de publicación crecientes: `minutesAgo(3)` es más vieja que `minutesAgo(1)`. */
export const minutesAgo = (minutes: number) =>
  new Date(Date.now() - minutes * 60_000);
