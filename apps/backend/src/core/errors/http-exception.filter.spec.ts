import {
  HttpStatus,
  Logger,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { ValidationError } from 'class-validator';
import { AppException } from './app-exception.js';
import { HttpExceptionFilter } from './http-exception.filter.js';
import { flattenValidationErrors } from './validation.js';

describe('HttpExceptionFilter', () => {
  const filter = new HttpExceptionFilter();

  it('conserva code, message y details de AppException', () => {
    const result = filter.toErrorBody(
      new AppException('EMAIL_TAKEN', 'Ya existe', HttpStatus.CONFLICT, {
        a: 1,
      }),
    );
    expect(result).toEqual({
      status: 409,
      body: { code: 'EMAIL_TAKEN', message: 'Ya existe', details: { a: 1 } },
    });
  });

  it('mapea excepciones HTTP de Nest a un code estable', () => {
    expect(filter.toErrorBody(new UnauthorizedException()).body.code).toBe(
      'SESSION_EXPIRED',
    );
    expect(filter.toErrorBody(new NotFoundException()).body.code).toBe(
      'NOT_FOUND',
    );
  });

  it('no filtra detalles de errores desconocidos', () => {
    vi.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);
    const result = filter.toErrorBody(new Error('secreto interno'));
    expect(result.status).toBe(500);
    expect(result.body.code).toBe('INTERNAL_ERROR');
    expect(JSON.stringify(result.body)).not.toContain('secreto interno');
  });
});

describe('flattenValidationErrors (CA-5)', () => {
  it('devuelve los mensajes por campo', () => {
    const error = new ValidationError();
    error.property = 'email';
    error.constraints = { isEmail: 'Correo inválido' };
    expect(flattenValidationErrors([error])).toEqual({
      email: ['Correo inválido'],
    });
  });
});
