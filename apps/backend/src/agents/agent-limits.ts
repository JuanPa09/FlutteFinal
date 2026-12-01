import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

/** Límites del MVP (RN-2.6). Provider propio para poder bajarlos en los tests. */
@Injectable()
export class AgentLimits {
  readonly maxAgentsPerAdmin: number;
  readonly maxSourcesPerAgent: number;
  readonly maxUploadBytes: number;

  constructor(config: ConfigService) {
    this.maxAgentsPerAdmin = config.get<number>('MAX_AGENTS_PER_ADMIN') ?? 20;
    this.maxSourcesPerAgent = config.get<number>('MAX_SOURCES_PER_AGENT') ?? 20;
    this.maxUploadBytes =
      (config.get<number>('MAX_UPLOAD_MB') ?? 20) * 1024 * 1024;
  }
}
