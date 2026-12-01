import { tmpdir } from 'node:os';
import { join } from 'node:path';

/** Variables de entorno de los tests e2e: siempre contra la base aislada docagents_test. */
export const TEST_ENV = {
  DATABASE_URL:
    process.env.TEST_DATABASE_URL ??
    'postgresql://docagents:docagents@localhost:5432/docagents_test',
  JWT_ACCESS_SECRET: 'e2e-secret-que-solo-existe-en-los-tests-0123456789',
  JWT_ACCESS_TTL: '15m',
  REFRESH_TOKEN_TTL_DAYS: '30',
  LOGIN_MAX_ATTEMPTS: '5',
  LOGIN_LOCK_MINUTES: '15',
  // Alto para que las suites no choquen con el throttling; auth-guards lo prueba aparte.
  AUTH_THROTTLE_LIMIT: '1000',
  STORAGE_DIR: join(tmpdir(), 'docagents-e2e-storage'),
  // Spec 003: los tests ejecutan el worker paso a paso y nunca llaman a Claude.
  INGESTION_WORKER_ENABLED: 'false',
  AI_PROVIDER: 'fake',
  ANALYSIS_DEBOUNCE_MS: '0',
  ANTHROPIC_API_KEY: '',
};
