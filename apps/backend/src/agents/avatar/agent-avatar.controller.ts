import {
  Controller,
  Delete,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Param,
  Put,
  Res,
  StreamableFile,
  UploadedFile,
  UseFilters,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import type { Response } from 'express';
import { CurrentUser } from '../../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../../auth/decorators/current-user.decorator.js';
import { Roles } from '../../auth/decorators/roles.decorator.js';
import { AppException } from '../../core/errors/app-exception.js';
import type { UploadedFileData } from '../sources.service.js';
import { AgentAvatarService } from './agent-avatar.service.js';
import { AvatarUploadLimitFilter } from './avatar-upload-limit.filter.js';

/** Spec 004, CA-8 a CA-10 (ADR-0007). Spec 005: el GET también para consumidores (RN-5.5). */
@Roles('ADMIN')
@Controller('agents/:id/avatar')
export class AgentAvatarController {
  constructor(private readonly avatars: AgentAvatarService) {}

  /** multipart/form-data con el campo `image`. */
  @Put()
  @UseInterceptors(FileInterceptor('image'))
  @UseFilters(AvatarUploadLimitFilter)
  upload(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @UploadedFile() file: UploadedFileData | undefined,
  ): Promise<{ avatarVersion: string }> {
    if (!file) {
      throw new AppException(
        'VALIDATION_ERROR',
        'Hay campos con errores',
        HttpStatus.BAD_REQUEST,
        { fields: { image: ['Selecciona una imagen'] } },
      );
    }
    return this.avatars.upload(user.id, id, file.buffer);
  }

  /** Spec 005, RN-5.5: también los consumidores, si el agente está Publicado. */
  @Get()
  @Roles('ADMIN', 'CONSUMER')
  async get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @Headers('if-none-match') ifNoneMatch: string | undefined,
    @Res({ passthrough: true }) res: Response,
  ): Promise<StreamableFile | undefined> {
    const avatar = await this.avatars.get(user, id);
    const etag = `"${avatar.version}"`;
    res.set({
      ETag: etag,
      // Privada: la ve su admin o, si está Publicado, un consumidor con sesión (RN-5.5).
      'Cache-Control': 'private, max-age=86400',
    });
    if (ifNoneMatch === etag) {
      res.status(HttpStatus.NOT_MODIFIED);
      return undefined;
    }
    return new StreamableFile(avatar.bytes, { type: 'image/webp' });
  }

  @Delete()
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<void> {
    return this.avatars.remove(user.id, id);
  }
}
