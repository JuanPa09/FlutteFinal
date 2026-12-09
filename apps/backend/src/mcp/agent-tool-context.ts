import type { ProposalView } from '../orders/orders.types.js';

/**
 * Quién consulta y desde dónde (spec 008, plan §4.1). Lo arma el backend; el modelo nunca
 * lo ve ni lo puede cambiar (constitución §6, RN-7.3).
 * - `chat`: conversación de un consumidor: catálogo y pedidos.
 * - `test`: conversación de prueba del admin: catálogo y propuestas que no se guardan (CA-21).
 * - `external`: cliente MCP externo (007): solo catálogo.
 */
export type AgentToolContext =
  | {
      kind: 'chat';
      agentId: string;
      consumerId: string;
      conversationId: string;
      replyId: string;
      onProposal?: (proposal: ProposalView) => void;
    }
  | {
      kind: 'test';
      agentId: string;
      onProposal?: (proposal: ProposalView) => void;
    }
  | { kind: 'external'; agentId: string };

/** Lo que devuelve una herramienta al modelo. */
export interface ToolOutcome {
  text: string;
  isError: boolean;
}
