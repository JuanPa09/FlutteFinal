import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    globalSetup: ['./test/global-setup.ts'],
    setupFiles: ['./test/setup-env.ts'],
    // Todos los archivos comparten la misma base de datos de pruebas.
    fileParallelism: false,
    // Cada prueba tarda < 0,5 s, pero hace HTTP, argon2 y Postgres reales: con la máquina
    // cargada (p. ej. justo después de la integración en el simulador) una llegó a pasar
    // los 5 s por defecto (validación de la spec 004). 15 s da margen sin ocultar cuelgues.
    testTimeout: 15_000,
  },
});
