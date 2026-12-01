import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Put,
} from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { AgentsService } from './agents.service.js';
import { AgentDetail, AgentSummary } from './agents.types.js';
import { UpdateAgentConfigDto } from './dto/agent-config.dto.js';
import { CreateAgentDto, UpdateAgentDto } from './dto/agent.dto.js';

@Roles('ADMIN')
@Controller('agents')
export class AgentsController {
  constructor(private readonly agents: AgentsService) {}

  @Get()
  list(@CurrentUser() user: AuthenticatedUser): Promise<AgentSummary[]> {
    return this.agents.list(user.id);
  }

  @Post()
  @HttpCode(HttpStatus.CREATED)
  create(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: CreateAgentDto,
  ): Promise<AgentDetail> {
    return this.agents.create(user.id, dto);
  }

  @Get(':id')
  get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<AgentDetail> {
    return this.agents.get(user.id, id);
  }

  @Patch(':id')
  update(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @Body() dto: UpdateAgentDto,
  ): Promise<AgentDetail> {
    return this.agents.update(user.id, id, dto);
  }

  /** Spec 004, CA-1 a CA-7 */
  @Put(':id/config')
  updateConfig(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @Body() dto: UpdateAgentConfigDto,
  ): Promise<AgentDetail> {
    return this.agents.updateConfig(user.id, id, dto);
  }

  /** Spec 004, CA-13, CA-14, CA-16 */
  @Post(':id/publish')
  @HttpCode(HttpStatus.OK)
  publish(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<AgentDetail> {
    return this.agents.publish(user.id, id);
  }

  /** Spec 004, CA-17 */
  @Post(':id/unpublish')
  @HttpCode(HttpStatus.OK)
  unpublish(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<AgentDetail> {
    return this.agents.unpublish(user.id, id);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<void> {
    return this.agents.remove(user.id, id);
  }
}
