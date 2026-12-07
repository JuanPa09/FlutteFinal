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

  it('aplica los valores por defecto del chat (spec 006)', () => {
    const env = validateEnv(base);
    expect(env.CHAT_DAILY_LIMIT).toBe(50);
    expect(env.CHAT_DAY_TIMEZONE).toBe('America/Guatemala');
    expect(env.ANTHROPIC_CHAT_MODEL).toBeUndefined();
    expect(env.ANTHROPIC_CHAT_EFFORT).toBe('low');
    expect(env.ANTHROPIC_CHAT_MAX_TOKENS).toBe(8192);
  });

  it('ANTHROPIC_CHAT_MODEL vacío cuenta como no definido', () => {
    expect(
      validateEnv({ ...base, ANTHROPIC_CHAT_MODEL: '' }).ANTHROPIC_CHAT_MODEL,
    ).toBeUndefined();
    expect(
      validateEnv({ ...base, ANTHROPIC_CHAT_MODEL: 'claude-sonnet-5-5' })
        .ANTHROPIC_CHAT_MODEL,
    ).toBe('claude-sonnet-5-5');
  });

  it('rechaza una zona horaria o un límite inválidos', () => {
    expect(() =>
      validateEnv({ ...base, CHAT_DAY_TIMEZONE: 'Marte/Olympus' }),
    ).toThrow(/Configuración inválida/);
    expect(() => validateEnv({ ...base, CHAT_DAILY_LIMIT: '0' })).toThrow(
      /Configuración inválida/,
    );
  });
});
