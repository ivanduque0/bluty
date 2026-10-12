import { expect, test } from '@playwright/test';
import { seed, setCmsUserPassword, unique } from './api';

// Its own user and browser: ending this session mustn't touch the admin's.
test.use({ storageState: { cookies: [], origins: [] } });

test('renews an expired session behind the scenes, and ends a revoked one', async ({
  page,
  context,
}) => {
  const email = `session-${unique()}@e2e.test`;
  const password = 'session-password-123';
  const userId = await seed.cmsUser(email, password);

  await page.goto('/login');
  await page.getByLabel('Correo electrónico').fill(email);
  await page.getByLabel('Contraseña').fill(password);
  await page.getByRole('button', { name: 'Entrar' }).click();
  await expect(page).toHaveURL(/\/contracts$/);
  const cookie = async (name: string) =>
    (await context.cookies()).find((c) => c.name === name)?.value;
  const firstRefresh = await cookie('bluty_refresh');

  // As if 15 minutes had passed: the access cookie expires with its token.
  await context.clearCookies({ name: 'bluty_access' });
  await page.reload();

  // Still in: a new access token, and the refresh token rotated (an access token issued
  // in the same second can be identical, so the refresh token is what proves it).
  await expect(page.getByRole('heading', { name: 'Contratos' })).toBeVisible();
  expect(await cookie('bluty_access')).toBeTruthy();
  expect(await cookie('bluty_refresh')).not.toBe(firstRefresh);

  // A super admin sets their password: every session of theirs is revoked.
  await setCmsUserPassword(userId, 'set-by-the-admin-456');
  await context.clearCookies({ name: 'bluty_access' });
  await page.reload();

  await expect(page).toHaveURL(/\/login/);
});
