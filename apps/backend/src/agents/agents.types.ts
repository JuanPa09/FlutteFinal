import {
  Agent,
  AgentStatus,
  Source,
  SourceStatus,
  SourceType,
} from '../generated/prisma/client.js';

export interface SourceView {
  id: string;
  type: SourceType;
  status: SourceStatus;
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
}

export interface AgentDetail extends AgentSummary {
  createdAt: Date;
  sources: SourceView[];
}

/** Nunca expone storageKey ni mimeType (RN-2.7). */
export function toSourceView(source: Source): SourceView {
  return {
    id: source.id,
    type: source.type,
    status: source.status,
    fileName: source.fileName,
    sizeBytes: source.sizeBytes,
    url: source.url,
    createdAt: source.createdAt,
  };
}

export function toSummary(
  agent: Agent & { _count: { sources: number } },
): AgentSummary {
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    status: agent.status,
    sourceCount: agent._count.sources,
    updatedAt: agent.updatedAt,
  };
}

export function toDetail(agent: Agent & { sources: Source[] }): AgentDetail {
  return {
    id: agent.id,
    name: agent.name,
    description: agent.description,
    status: agent.status,
    sourceCount: agent.sources.length,
    updatedAt: agent.updatedAt,
    createdAt: agent.createdAt,
    sources: agent.sources.map(toSourceView),
  };
}

/** RN-2.3: unicidad sin distinguir mayúsculas. */
export function nameKeyOf(name: string): string {
  return name.trim().toLowerCase();
}
