import { Module } from '@nestjs/common';
import { CatalogController } from './catalog.controller.js';
import { CatalogService } from './catalog.service.js';
import { FavoritesController } from './favorites.controller.js';
import { FavoritesService } from './favorites.service.js';

/** Spec 005: catálogo y favoritos del consumidor (bounded context propio). */
@Module({
  controllers: [CatalogController, FavoritesController],
  providers: [CatalogService, FavoritesService],
})
export class CatalogModule {}
