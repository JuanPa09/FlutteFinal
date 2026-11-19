import { HttpStatus } from '@nestjs/common';
import { AppException } from '../core/errors/app-exception.js';

/** CA-12: cualquier problema con la sesión responde igual. */
export const sessionExpired = () =>
  new AppException(
    'SESSION_EXPIRED',
    'Tu sesión expiró, vuelve a iniciar sesión',
    HttpStatus.UNAUTHORIZED,
  );
