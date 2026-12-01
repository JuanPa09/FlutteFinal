import {
  Body,
  Controller,
  Delete,
  HttpCode,
  HttpStatus,
  Param,
  Post,
  UploadedFile,
  UseFilters,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { AppException } from '../core/errors/app-exception.js';
import { SourceView } from './agents.types.js';
import { AddUrlDto } from './dto/add-url.dto.js';
import { SourcesService } from './sources.service.js';
import type { UploadedFileData } from './sources.service.js';
import { UploadLimitFilter } from './upload-limit.filter.js';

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

  /** multipart/form-data con el campo `file` (un archivo por petición: progreso por archivo, CA-15). */
  @Post('files')
  @HttpCode(HttpStatus.CREATED)
  @UseInterceptors(FileInterceptor('file'))
  @UseFilters(UploadLimitFilter)
  addFile(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @UploadedFile() file: UploadedFileData | undefined,
  ): Promise<SourceView> {
    if (!file) {
      throw new AppException(
        'VALIDATION_ERROR',
        'Hay campos con errores',
        HttpStatus.BAD_REQUEST,
        {
          fields: { file: ['Selecciona un archivo'] },
        },
      );
    }
    return this.sources.addFile(user.id, agentId, file);
  }

  @Delete(':sourceId')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Param('sourceId') sourceId: string,
  ): Promise<void> {
    return this.sources.remove(user.id, agentId, sourceId);
  }
}
