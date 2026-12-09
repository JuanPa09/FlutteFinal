import { Logger } from '@nestjs/common';
import type { McpClientFactory } from '../mcp/mcp-client.factory.js';
import type { AgentToolContext } from '../mcp/agent-tool-context.js';
import type { AgentTools } from './model/chat-model.js';

const logger = new Logger('AgentTools');

/**
 * Spec 007 (plan §5.3): abre las herramientas del MCP interno para una respuesta y las cierra
 * al terminar, también si falla o se detiene. Un agente sin catálogo no tiene (CA-5); si la
 * conexión interna falla, el agente responde sin herramientas.
 */
export async function withAgentTools<T>(
  factory: McpClientFactory,
  context: AgentToolContext,
  run: (tools: AgentTools | undefined) => Promise<T>,
): Promise<T> {
  let tools: AgentTools | undefined;
  try {
    tools = (await factory.connect(context)) ?? undefined;
  } catch (error) {
    logger.error(
      `No se pudieron abrir las herramientas del agente ${context.agentId}`,
      error as Error,
    );
  }
  try {
    return await run(tools);
  } finally {
    await tools?.close().catch((error: unknown) => {
      logger.warn(`Al cerrar las herramientas: ${(error as Error).message}`);
    });
  }
}
