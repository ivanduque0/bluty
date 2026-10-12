import { expect, test as setup } from '@playwright/test';
import { E2E } from './env';

setup('log in as the seeded super admin', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Correo electrónico').fill(E2E.admin.email);
  await page.getByLabel('Contraseña').fill(E2E.admin.password);
  await page.getByRole('button', { name: 'Entrar' }).click();

  await expect(page).toHaveURL(/\/contracts$/);
  await page.context().storageState({ path: E2E.adminState });
});
