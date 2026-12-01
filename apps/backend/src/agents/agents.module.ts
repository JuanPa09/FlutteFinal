import { Module } from '@nestjs/common';
import { MulterModule } from '@nestjs/platform-express';
import { memoryStorage } from 'multer';
import { AgentLimits } from './agent-limits.js';
import { AgentLimitsModule } from './agent-limits.module.js';
import { AgentsController } from './agents.controller.js';
import { AgentsService } from './agents.service.js';
import { SourcesController } from './sources.controller.js';
import { SourcesService } from './sources.service.js';
import { UploadLimitFilter } from './upload-limit.filter.js';

@Module({
  imports: [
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
  controllers: [AgentsController, SourcesController],
  providers: [AgentsService, SourcesService, UploadLimitFilter],
})
export class AgentsModule {}
