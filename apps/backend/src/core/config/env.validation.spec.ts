import 'reflect-metadata';
import { validateEnv } from './env.validation.js';

const base = {
  DATABASE_URL: 'postgresql://x',
  JWT_ACCESS_SECRET: 'x'.repeat(40),
};

describe('validateEnv', () => {
  it('aplica los valores por defecto de la spec 003', () => {
    const env = validateEnv(base);
    expect(env.ANTHROPIC_MODEL).toBe('claude-opus-5-5');
    expect(env.AI_PROVIDER).toBe('anthropic');
    expect(env.INGESTION_WORKER_ENABLED).toBe(true);
    expect(env.MAX_PDF_PAGES).toBe(100);
  });

  it('INGESTION_WORKER_ENABLED="false" realmente apaga el worker', () => {
    expect(
      validateEnv({ ...base, INGESTION_WORKER_ENABLED: 'false' })
        .INGESTION_WORKER_ENABLED,
    ).toBe(false);
    expect(
      validateEnv({ ...base, INGESTION_WORKER_ENABLED: 'true' })
        .INGESTION_WORKER_ENABLED,
    ).toBe(true);
  });

  it('rechaza un proveedor de IA desconocido', () => {
    expect(() => validateEnv({ ...base, AI_PROVIDER: 'openai' })).toThrow(
      /Configuración inválida/,
    );
  });
});
