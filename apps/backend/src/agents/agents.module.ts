import { Module } from '@nestjs/common';
import { AgentLimits } from './agent-limits.js';
import { AgentsController } from './agents.controller.js';
import { AgentsService } from './agents.service.js';

@Module({
  controllers: [AgentsController],
  providers: [AgentsService, AgentLimits],
})
export class AgentsModule {}
