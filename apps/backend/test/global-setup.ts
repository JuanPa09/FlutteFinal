import { execSync } from 'node:child_process';
import { TEST_ENV } from './test-env.js';

/** Aplica las migraciones a docagents_test una vez antes de toda la suite e2e. */
export default function setup(): void {
  execSync('npx prisma migrate deploy', {
    stdio: 'pipe',
    env: { ...process.env, DATABASE_URL: TEST_ENV.DATABASE_URL },
  });
}
