import { INestApplication, Type } from '@nestjs/common';
import { Test, TestingModuleBuilder } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/core/configure-app.js';
import { PrismaService } from '../src/core/prisma/prisma.service.js';

export interface TestContext {
  app: INestApplication<App>;
  prisma: PrismaService;
  http: () => ReturnType<typeof request>;
}

export interface TestAppOptions {
  /** Controladores extra solo para pruebas (p. ej. rutas protegidas por rol). */
  controllers?: Type<unknown>[];
  customize?: (builder: TestingModuleBuilder) => TestingModuleBuilder;
}

export async function createTestApp({
  controllers = [],
  customize,
}: TestAppOptions = {}): Promise<TestContext> {
  let builder = Test.createTestingModule({
    imports: [AppModule],
    controllers,
  });
  if (customize) builder = customize(builder);
  const moduleRef = await builder.compile();
  const app = configureApp(
    moduleRef.createNestApplication<INestApplication<App>>(),
  );
  await app.init();
  return {
    app: app as INestApplication<App>,
    prisma: app.get(PrismaService),
    http: () => request(app.getHttpServer()),
  };
}

export async function resetDatabase(prisma: PrismaService): Promise<void> {
  await prisma.$executeRawUnsafe(
    'TRUNCATE TABLE "refresh_tokens", "users" RESTART IDENTITY CASCADE',
  );
}

export const validConsumer = {
  fullName: 'Ana Pérez',
  email: 'ana@ejemplo.com',
  password: 'Secreta123',
  role: 'CONSUMER',
};

export const validAdmin = {
  fullName: 'Carlos Ruiz',
  email: 'carlos@tienda.com',
  password: 'Secreta123',
  role: 'ADMIN',
  businessName: 'Tienda Natural',
};
