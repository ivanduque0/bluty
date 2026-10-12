import { expect, test } from '@playwright/test';
import { unique } from './api';

test('creates a contract, adds a gate and blocks remote opening', async ({
  page,
}) => {
  const name = `Torres ${unique()}`;
  await page.goto('/contracts');

  await page.getByRole('button', { name: 'Nuevo contrato' }).first().click();
  const dialog = page.getByRole('dialog');
  await dialog.getByLabel('Nombre').fill(name);
  // The time zone picker searches as you type.
  await dialog.getByRole('combobox').click();
  await page.getByPlaceholder('Buscar ciudad, región o UTC…').fill('caracas');
  await page.getByRole('option', { name: /Caracas/ }).click();
  await dialog.getByRole('button', { name: 'Crear contrato' }).click();

  // Lands on the new contract's page.
  await expect(page.getByRole('heading', { name })).toBeVisible();
  // In the details card (the closing dialog's picker shows it too).
  await expect(
    page.getByRole('definition').filter({ hasText: 'America/Caracas' }),
  ).toBeVisible();

  await page.getByRole('button', { name: 'Nueva puerta' }).click();
  await page.getByRole('dialog').getByLabel('Nombre').fill('Portón principal');
  await page.getByRole('button', { name: 'Crear puerta' }).click();
  await expect(
    page.getByRole('cell', { name: 'Portón principal', exact: true }),
  ).toBeVisible();

  // Switched off: blocked for the whole contract.
  const remote = page.getByRole('switch', { name: /Apertura remota/ });
  await expect(remote).toBeChecked();
  await remote.click();
  await expect(remote).not.toBeChecked();
  await page.reload();
  await expect(
    page.getByRole('switch', { name: /Apertura remota/ }),
  ).not.toBeChecked();
});
