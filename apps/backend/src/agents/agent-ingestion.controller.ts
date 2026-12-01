import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Post,
  Put,
} from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { AgentIngestionService } from './agent-ingestion.service.js';
import { AnalysisView, ProductView } from './agents.types.js';
import { SetCurrencyDto, SetTypeDto } from './dto/ingestion.dto.js';

/** Endpoints de la spec 003 (plan §8). */
@Roles('ADMIN')
@Controller('agents/:agentId')
export class AgentIngestionController {
  constructor(private readonly ingestion: AgentIngestionService) {}

  @Get('catalog')
  catalog(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<{ currency: string | null; products: ProductView[] }> {
    return this.ingestion.catalog(user.id, agentId);
  }

  @Post('sources/:sourceId/retry')
  @HttpCode(HttpStatus.ACCEPTED)
  retrySource(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Param('sourceId') sourceId: string,
  ): Promise<void> {
    return this.ingestion.retrySource(user.id, agentId, sourceId);
  }

  @Post('reprocess')
  @HttpCode(HttpStatus.ACCEPTED)
  reprocess(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<void> {
    return this.ingestion.reprocess(user.id, agentId);
  }

  @Post('analysis/retry')
  @HttpCode(HttpStatus.ACCEPTED)
  retryAnalysis(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<void> {
    return this.ingestion.retryAnalysis(user.id, agentId);
  }

  @Put('type')
  setType(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Body() dto: SetTypeDto,
  ): Promise<AnalysisView> {
    return this.ingestion.setType(user.id, agentId, dto.type);
  }

  @Put('currency')
  setCurrency(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Body() dto: SetCurrencyDto,
  ): Promise<AnalysisView> {
    return this.ingestion.setCurrency(user.id, agentId, dto.currency);
  }
}
