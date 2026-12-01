import { Module } from '@nestjs/common';
import { AgentLimits } from './agent-limits.js';
import { AgentsController } from './agents.controller.js';
import { AgentsService } from './agents.service.js';
import { SourcesController } from './sources.controller.js';
import { SourcesService } from './sources.service.js';

@Module({
  controllers: [AgentsController, SourcesController],
  providers: [AgentsService, SourcesService, AgentLimits],
})
export class AgentsModule {}
