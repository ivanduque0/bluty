import { config } from 'dotenv';
import tsconfigPaths from 'vite-tsconfig-paths';
import { defineConfig } from 'vitest/config';

// Values from .env.test override the shell, so e2e tests never hit the development database.
const testEnv = config({
  path: '.env.test',
  override: true,
  quiet: true,
}).parsed;

export default defineConfig({
  plugins: [tsconfigPaths()],
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    env: testEnv,
    globalSetup: ['./test/setup/global-setup.ts'],
    // Test files share one database and truncate it, so they must not run in parallel.
    fileParallelism: false,
  },
});
