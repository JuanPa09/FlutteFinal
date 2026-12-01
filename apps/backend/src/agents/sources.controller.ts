import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Param,
  Post,
} from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { SourceView } from './agents.types.js';
import { AddUrlDto } from './dto/add-url.dto.js';
import { SourcesService } from './sources.service.js';

@Roles('ADMIN')
@Controller('agents/:agentId/sources')
export class SourcesController {
  constructor(private readonly sources: SourcesService) {}

  @Post('urls')
  @HttpCode(HttpStatus.CREATED)
  addUrl(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Body() dto: AddUrlDto,
  ): Promise<SourceView> {
    return this.sources.addUrl(user.id, agentId, dto.url);
  }
}
