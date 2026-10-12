import { expect, test } from '@playwright/test';
import { E2E } from './env';

// Logged out: these tests start without the admin's session.
test.use({ storageState: { cookies: [], origins: [] } });

test('sends logged-out visitors to the login page, and back after logging in', async ({
  page,
}) => {
  await page.goto('/units');
  await expect(page).toHaveURL(/\/login\?next=%2Funits/);

  await page.getByLabel('Correo electrónico').fill(E2E.admin.email);
  await page.getByLabel('Contraseña').fill(E2E.admin.password);
  await page.getByRole('button', { name: 'Entrar' }).click();

  await expect(page).toHaveURL(/\/units$/);
  await expect(page.getByRole('heading', { name: 'Unidades' })).toBeVisible();
});

test('rejects a wrong password', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Correo electrónico').fill('nobody@e2e.test');
  await page.getByLabel('Contraseña').fill('not-the-password');
  await page.getByRole('button', { name: 'Entrar' }).click();

  await expect(
    page.getByText('Correo o contraseña incorrectos.'),
  ).toBeVisible();
  await expect(page).toHaveURL(/\/login/);
});
