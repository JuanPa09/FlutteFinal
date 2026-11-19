import { INestApplication } from '@nestjs/common';
import { HttpExceptionFilter } from './errors/http-exception.filter.js';
import { createValidationPipe } from './errors/validation.js';

/** Configuración compartida entre `main.ts` y los tests e2e. */
export function configureApp(app: INestApplication): INestApplication {
  app.useGlobalPipes(createValidationPipe());
  app.useGlobalFilters(new HttpExceptionFilter());
  app.enableShutdownHooks();
  return app;
}
