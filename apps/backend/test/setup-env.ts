import { TEST_ENV } from './test-env.js';

// process.env tiene prioridad sobre .env en ConfigModule.
Object.assign(process.env, TEST_ENV);
