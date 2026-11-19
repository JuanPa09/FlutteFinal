import { HttpStatus, ValidationError, ValidationPipe } from '@nestjs/common';
import { AppException } from './app-exception.js';

/** Aplana los errores de class-validator a `{ campo: [mensajes] }`. */
export function flattenValidationErrors(
  errors: ValidationError[],
  parent = '',
): Record<string, string[]> {
  const result: Record<string, string[]> = {};
  for (const error of errors) {
    const field = parent ? `${parent}.${error.property}` : error.property;
    if (error.constraints) {
      result[field] = Object.values(error.constraints);
    }
    if (error.children?.length) {
      Object.assign(result, flattenValidationErrors(error.children, field));
    }
  }
  return result;
}

export function createValidationPipe(): ValidationPipe {
  return new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
    exceptionFactory: (errors) =>
      new AppException(
        'VALIDATION_ERROR',
        'Hay campos con errores',
        HttpStatus.BAD_REQUEST,
        { fields: flattenValidationErrors(errors) },
      ),
  });
}
