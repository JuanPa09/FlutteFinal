import { Module } from '@nestjs/common';
import { MulterModule } from '@nestjs/platform-express';
import { memoryStorage } from 'multer';
import { IngestionModule } from '../ingestion/ingestion.module.js';
import { AgentAvatarController } from './avatar/agent-avatar.controller.js';
import { AgentAvatarService } from './avatar/agent-avatar.service.js';
import { AvatarUploadLimitFilter } from './avatar/avatar-upload-limit.filter.js';
import { AvatarProcessor } from './avatar/avatar.processor.js';
import { AgentIngestionController } from './agent-ingestion.controller.js';
import { AgentIngestionService } from './agent-ingestion.service.js';
import { AgentLimits } from './agent-limits.js';
import { AgentLimitsModule } from './agent-limits.module.js';
import { AgentsController } from './agents.controller.js';
import { AgentsService } from './agents.service.js';
import { CatalogController } from './products/catalog.controller.js';
import { CatalogService } from './products/catalog.service.js';
import { SourcesController } from './sources.controller.js';
import { SourcesService } from './sources.service.js';
import { UploadLimitFilter } from './upload-limit.filter.js';

@Module({
  imports: [
    // AgentsModule → IngestionModule (nunca al revés): evita la dependencia circular.
    IngestionModule,
    AgentLimitsModule,
    MulterModule.registerAsync({
      imports: [AgentLimitsModule],
      inject: [AgentLimits],
      useFactory: (limits: AgentLimits) => ({
        storage: memoryStorage(),
        // Multer corta la subida al superar el límite: nunca carga más de esto en memoria (CA-13).
        limits: { fileSize: limits.maxUploadBytes, files: 1, fields: 5 },
        // Nombres de archivo en UTF-8 ("Catálogo Jabón.pdf"), no Latin-1.
        defParamCharset: 'utf8',
      }),
    }),
  ],
  controllers: [
    AgentsController,
    SourcesController,
    AgentIngestionController,
    AgentAvatarController,
    // Spec 011
    CatalogController,
  ],
  providers: [
    AgentsService,
    SourcesService,
    AgentIngestionService,
    CatalogService,
    UploadLimitFilter,
    // Spec 004 (ADR-0007)
    AgentAvatarService,
    AvatarUploadLimitFilter,
    { provide: AvatarProcessor, useFactory: () => new AvatarProcessor() },
  ],
})
export class AgentsModule {}
