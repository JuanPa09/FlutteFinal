import { Controller, Get, Param, Query } from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { CatalogService } from './catalog.service.js';
import { CatalogAgent, CatalogPage } from './catalog.types.js';
import { SearchCatalogDto } from './dto/search-catalog.dto.js';

/** Spec 005: lo que ve el consumidor. CA-20: un admin no tiene acceso. */
@Roles('CONSUMER')
@Controller('catalog/agents')
export class CatalogController {
  constructor(private readonly catalog: CatalogService) {}

  @Get()
  browse(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: SearchCatalogDto,
  ): Promise<CatalogPage> {
    return this.catalog.browse(user.id, query);
  }

  @Get(':id')
  get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<CatalogAgent> {
    return this.catalog.get(user.id, id);
  }
}
