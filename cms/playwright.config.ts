import { defineConfig, devices } from '@playwright/test';
import { E2E } from './e2e/env';

const env = {
  E2E_API_PORT: String(E2E.apiPort),
  E2E_CMS_PORT: String(E2E.cmsPort),
  E2E_ADMIN_EMAIL: E2E.admin.email,
  E2E_ADMIN_PASSWORD: E2E.admin.password,
};

/**
 * End-to-end tests in a real browser against the real API and database (bluty_test,
 * reset on every run). Both servers are built and started here, on their own ports.
 */
export default defineConfig({
  testDir: './e2e',
  // One database for everyone: tests run one at a time.
  workers: 1,
  fullyParallel: false,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [['list'], ['html', { open: 'never' }]] : 'list',
  timeout: 30_000,
  expect: { timeout: 10_000 },
  use: {
    baseURL: `http://localhost:${E2E.cmsPort}`,
    locale: 'es-VE',
    timezoneId: 'America/Caracas',
    trace: 'retain-on-failure',
  },
  projects: [
    // Logs in once; the rest reuse the session (login is rate-limited per email).
    { name: 'setup', testMatch: /auth\.setup\.ts/ },
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'], storageState: E2E.adminState },
      dependencies: ['setup'],
    },
  ],
  webServer: [
    {
      command: './e2e/start-api.sh',
      url: `http://localhost:${E2E.apiPort}/health`,
      env,
      timeout: 180_000,
      stdout: 'ignore',
      stderr: 'pipe',
    },
    {
      command: './e2e/start-cms.sh',
      url: `http://localhost:${E2E.cmsPort}/login`,
      env,
      timeout: 300_000,
      stdout: 'ignore',
      stderr: 'pipe',
    },
  ],
});
