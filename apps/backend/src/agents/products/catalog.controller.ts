import { Body, Controller, Get, Param, Patch } from '@nestjs/common';
import { CurrentUser } from '../../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../../auth/decorators/current-user.decorator.js';
import { Roles } from '../../auth/decorators/roles.decorator.js';
import { CatalogService } from './catalog.service.js';
import type { CatalogView } from './catalog.types.js';
import { UpdateCatalogItemDto } from './dto/catalog.dto.js';

/** Catálogo del admin: spec 003 (CA-11) y spec 011 (plan §5). */
@Roles('ADMIN')
@Controller('agents/:agentId/catalog')
export class CatalogController {
  constructor(private readonly catalog: CatalogService) {}

  @Get()
  get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<CatalogView> {
    return this.catalog.catalog(user.id, agentId);
  }

  @Patch('items')
  update(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Body() dto: UpdateCatalogItemDto,
  ): Promise<CatalogView> {
    return this.catalog.update(user.id, agentId, dto);
  }
}
