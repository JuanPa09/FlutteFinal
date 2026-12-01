import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  Injectable,
  PayloadTooLargeException,
} from '@nestjs/common';
import type { Response } from 'express';
import { HttpExceptionFilter } from '../../core/errors/http-exception.filter.js';
import { AgentErrors } from '../agent-errors.js';
import { AgentLimits } from '../agent-limits.js';

/**
 * CA-9: multer corta en el límite general de subida (20 MB); el de la imagen (5 MB) lo aplica el
 * servicio. Ambos casos responden con el mismo código y texto.
 */
@Injectable()
@Catch(PayloadTooLargeException)
export class AvatarUploadLimitFilter implements ExceptionFilter {
  private readonly formatter = new HttpExceptionFilter();

  constructor(private readonly limits: AgentLimits) {}

  catch(_exception: PayloadTooLargeException, host: ArgumentsHost): void {
    const maxMb = Math.round(this.limits.maxAvatarBytes / (1024 * 1024));
    const { status, body } = this.formatter.toErrorBody(
      AgentErrors.imageTooLarge(maxMb),
    );
    host.switchToHttp().getResponse<Response>().status(status).json(body);
  }
}
