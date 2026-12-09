import type Anthropic from '@anthropic-ai/sdk';
import { Injectable, Optional } from '@nestjs/common';
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { InMemoryTransport } from '@modelcontextprotocol/sdk/inMemory.js';
import type { AgentTools } from '../chat/model/chat-model.js';
import { OrderToolsService } from '../orders/order-tools.service.js';
import type { AgentToolContext } from './agent-tool-context.js';
import { createAgentMcpServer } from './catalog-mcp-server.js';
import { CatalogToolsService } from './catalog-tools.service.js';

/**
 * El chat como cliente del MCP interno, en el mismo proceso (plan 007 §4.3, ADR-0009).
 * Se abre por respuesta y se cierra al terminar.
 */
@Injectable()
export class McpClientFactory {
  constructor(
    private readonly tools: CatalogToolsService,
    @Optional() private readonly orders?: OrderToolsService,
  ) {}

  /** null si el agente no tiene herramientas (007, CA-5). */
  async connect(context: AgentToolContext): Promise<AgentTools | null> {
    const server = await createAgentMcpServer(context, {
      catalog: this.tools,
      orders: this.orders,
    });
    const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
    const client = new Client({ name: 'docagents-chat', version: '1.0.0' });
    await server.connect(serverSide);
    await client.connect(clientSide);

    const close = async () => {
      await client.close();
      await server.close();
    };
    if (!client.getServerCapabilities()?.tools) {
      await close();
      return null;
    }
    const { tools } = await client.listTools();
    return {
      definitions: tools.map((tool) => ({
        name: tool.name,
        description: tool.description,
        input_schema: tool.inputSchema as Anthropic.Tool.InputSchema,
      })),
      async call(name, input, signal) {
        try {
          const result = await client.callTool(
            { name, arguments: input },
            undefined,
            { signal },
          );
          const text = (result.content as { type: string; text?: string }[])
            .filter((part) => part.type === 'text')
            .map((part) => part.text)
            .join('\n');
          return { text, isError: result.isError === true };
        } catch (error) {
          // Detener (CA-12) corta la respuesta; cualquier otro error vuelve al agente (CA-7).
          if (signal.aborted) throw error;
          return {
            text: `Error: ${error instanceof Error ? error.message : String(error)}`,
            isError: true,
          };
        }
      },
      close,
    };
  }
}
