import {
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Put,
} from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { FavoriteItem } from './catalog.types.js';
import { FavoritesService } from './favorites.service.js';

/** Spec 005: favoritos. Cada consumidor solo ve y cambia los suyos (CA-20). */
@Roles('CONSUMER')
@Controller('catalog/favorites')
export class FavoritesController {
  constructor(private readonly favorites: FavoritesService) {}

  @Get()
  list(@CurrentUser() user: AuthenticatedUser): Promise<FavoriteItem[]> {
    return this.favorites.list(user.id);
  }

  @Put(':agentId')
  @HttpCode(HttpStatus.NO_CONTENT)
  add(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<void> {
    return this.favorites.add(user.id, agentId);
  }

  @Delete(':agentId')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<void> {
    return this.favorites.remove(user.id, agentId);
  }
}
