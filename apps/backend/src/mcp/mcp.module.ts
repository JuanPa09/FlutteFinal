import { Module } from '@nestjs/common';
import { OrdersModule } from '../orders/orders.module.js';
import { CatalogToolsService } from './catalog-tools.service.js';
import { McpClientFactory } from './mcp-client.factory.js';
import { McpController } from './mcp.controller.js';

/** Spec 007: servidor MCP interno (ADR-0002, ADR-0009). */
@Module({
  // Spec 008: herramientas de pedidos.
  imports: [OrdersModule],
  controllers: [McpController],
  providers: [CatalogToolsService, McpClientFactory],
  exports: [McpClientFactory],
})
export class McpModule {}
