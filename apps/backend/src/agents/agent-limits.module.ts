import { Module } from '@nestjs/common';
import { AgentLimits } from './agent-limits.js';

/** Separado para que MulterModule también pueda inyectar los límites. */
@Module({ providers: [AgentLimits], exports: [AgentLimits] })
export class AgentLimitsModule {}
