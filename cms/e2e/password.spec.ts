import { expect, test } from '@playwright/test';
import { unique } from './api';

test('a super admin creates a staff account, who changes their own password', async ({
  page,
  browser,
}) => {
  const email = `staff-${unique()}@e2e.test`;
  const initial = 'initial-password-123';
  const changed = 'changed-password-456';

  await page.goto('/cms-users');
  await page.getByRole('button', { name: 'Nuevo usuario' }).click();
  const dialog = page.getByRole('dialog');
  await dialog.getByLabel('Nombre completo').fill('Luis Pérez');
  await dialog.getByLabel('Correo electrónico').fill(email);
  await dialog.getByLabel('Contraseña inicial').fill(initial);
  await dialog.getByRole('button', { name: 'Crear usuario' }).click();
  await expect(page.getByText(email)).toBeVisible();

  // The new user, in their own browser.
  const staff = await browser.newPage({
    storageState: { cookies: [], origins: [] },
  });
  await staff.goto('/login');
  await staff.getByLabel('Correo electrónico').fill(email);
  await staff.getByLabel('Contraseña').fill(initial);
  await staff.getByRole('button', { name: 'Entrar' }).click();
  await expect(staff).toHaveURL(/\/contracts$/);
  // Devices are for super admins only.
  await expect(staff.getByRole('link', { name: 'Dispositivos' })).toHaveCount(
    0,
  );

  await staff.goto('/account');
  await staff.getByLabel('Contraseña actual', { exact: true }).fill(initial);
  await staff.getByLabel('Nueva contraseña', { exact: true }).fill(changed);
  await staff.getByLabel('Repite la contraseña', { exact: true }).fill(changed);
  await staff.getByRole('button', { name: 'Cambiar contraseña' }).click();
  await expect(staff.getByText(/Contraseña cambiada/)).toBeVisible();

  // Still logged in here, with the fresh session.
  await staff.reload();
  await expect(staff.getByRole('heading', { name: 'Mi cuenta' })).toBeVisible();
  await staff.close();
});
