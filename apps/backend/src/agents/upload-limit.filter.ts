import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  Injectable,
  PayloadTooLargeException,
} from '@nestjs/common';
import type { Response } from 'express';
import { HttpExceptionFilter } from '../core/errors/http-exception.filter.js';
import { AgentErrors } from './agent-errors.js';
import { AgentLimits } from './agent-limits.js';

/** CA-13: el 413 que lanza multer al superar el límite, con el código y texto de la spec. */
@Injectable()
@Catch(PayloadTooLargeException)
export class UploadLimitFilter implements ExceptionFilter {
  private readonly formatter = new HttpExceptionFilter();

  constructor(private readonly limits: AgentLimits) {}

  catch(_exception: PayloadTooLargeException, host: ArgumentsHost): void {
    const maxMb = Math.round(this.limits.maxUploadBytes / (1024 * 1024));
    const { status, body } = this.formatter.toErrorBody(
      AgentErrors.fileTooLarge(maxMb),
    );
    host.switchToHttp().getResponse<Response>().status(status).json(body);
  }
}
