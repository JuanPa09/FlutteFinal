import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { validateEnv } from './core/config/env.validation.js';
import { PrismaModule } from './core/prisma/prisma.module.js';
import { StorageModule } from './core/storage/storage.module.js';
import { SecurityModule } from './core/security/security.module.js';
import { AuthModule } from './auth/auth.module.js';
import { AgentsModule } from './agents/agents.module.js';
import { IngestionModule } from './ingestion/ingestion.module.js';
import { CatalogModule } from './catalog/catalog.module.js';
import { ChatModule } from './chat/chat.module.js';
import { McpModule } from './mcp/mcp.module.js';
import { OrdersModule } from './orders/orders.module.js';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      validate: validateEnv,
    }),
    PrismaModule,
    StorageModule,
    SecurityModule,
    AuthModule,
    AgentsModule,
    IngestionModule,
    CatalogModule,
    ChatModule,
    McpModule,
    OrdersModule,
  ],
})
export class AppModule {}
