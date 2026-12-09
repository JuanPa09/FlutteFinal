import { Controller, Delete, Get, Param, Post, Req, Res } from '@nestjs/common';
import { StreamableHTTPServerTransport } from '@modelcontextprotocol/sdk/server/streamableHttp.js';
import type { Request, Response } from 'express';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { AgentErrors } from '../agents/agent-errors.js';
import { PrismaService } from '../core/prisma/prisma.service.js';
import { createAgentMcpServer } from './catalog-mcp-server.js';
import { CatalogToolsService } from './catalog-tools.service.js';

/**
 * MCP interno para clientes externos (spec 007, CA-16, CA-17; plan §4.4): Streamable HTTP
 * sin sesión, con la misma sesión y las mismas reglas de acceso que la app.
 */
@Roles('ADMIN', 'CONSUMER')
@Controller('mcp/agents/:agentId')
export class McpController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tools: CatalogToolsService,
  ) {}

  @Post()
  async handle(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Req() req: Request,
    @Res() res: Response,
  ): Promise<void> {
    await this.assertAccess(user, agentId);
    // Sin sesión: un servidor y un transporte por pedido (ADR-0009).
    // 007, CA-17: los clientes externos solo ven el catálogo (008: sin herramientas de pedidos).
    const server = await createAgentMcpServer(
      { kind: 'external', agentId },
      { catalog: this.tools },
    );
    const transport = new StreamableHTTPServerTransport({
      sessionIdGenerator: undefined,
      enableJsonResponse: true,
    });
    res.on('close', () => {
      void transport.close();
      void server.close();
    });
    await server.connect(transport);
    await transport.handleRequest(req, res, req.body);
  }

  /** Sin sesión no hay canal de notificaciones (GET) ni sesión que cerrar (DELETE). */
  @Get()
  notifications(@Res() res: Response): void {
    methodNotAllowed(res);
  }

  @Delete()
  closeSession(@Res() res: Response): void {
    methodNotAllowed(res);
  }

  /** CA-16: el admin, a sus agentes; el consumidor, a los Publicados. Si no, no existe. */
  private async assertAccess(
    user: AuthenticatedUser,
    agentId: string,
  ): Promise<void> {
    const agent = await this.prisma.agent.findUnique({
      where: { id: agentId },
      select: { ownerId: true, status: true },
    });
    const allowed =
      agent !== null &&
      (user.role === 'ADMIN'
        ? agent.ownerId === user.id
        : agent.status === 'PUBLISHED');
    if (!allowed) throw AgentErrors.notFound();
  }
}

function methodNotAllowed(res: Response): void {
  res
    .status(405)
    .set('Allow', 'POST')
    .json({
      jsonrpc: '2.0',
      error: { code: -32000, message: 'Method not allowed.' },
      id: null,
    });
}
