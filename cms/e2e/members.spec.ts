import { expect, test } from '@playwright/test';
import { seed, unique } from './api';

test('adds a member to a unit and gives them a weekly schedule', async ({
  page,
}) => {
  const contractId = await seed.contract(`Residencias ${unique()}`);
  await page.goto(`/units?contract=${contractId}`);

  await page.getByRole('button', { name: 'Nueva unidad' }).first().click();
  await page.getByRole('dialog').getByLabel('Nombre').fill('Apto 4B');
  await page.getByRole('button', { name: 'Crear unidad' }).click();
  await page.getByRole('link', { name: 'Apto 4B' }).click();
  await expect(page.getByRole('heading', { name: 'Apto 4B' })).toBeVisible();

  // Two steps: the phone, then the details of a new account.
  await page.getByRole('button', { name: 'Agregar miembro' }).click();
  const dialog = page.getByRole('dialog');
  // A valid Venezuelan mobile, different on every run.
  await dialog
    .getByLabel('Teléfono')
    .fill(`0414${String(Date.now()).slice(-7)}`);
  await dialog.getByRole('button', { name: 'Continuar' }).click();
  await expect(dialog.getByText('Cuenta nueva')).toBeVisible();
  await dialog.getByLabel('Nombre completo').fill('María Gómez');
  await dialog.getByRole('radio', { name: /Secundario/ }).check();
  await dialog.getByRole('button', { name: 'Agregar' }).click();

  const row = page.getByRole('row', { name: /María Gómez/ });
  await expect(row).toBeVisible();
  await expect(row.getByText('A toda hora')).toBeVisible();

  await row.getByRole('button', { name: 'Acciones de «María Gómez»' }).click();
  await page.getByRole('menuitem', { name: 'Horario' }).click();
  await page.getByRole('radio', { name: /Solo en estos horarios/ }).check();
  await page.getByRole('button', { name: 'Guardar horario' }).click();

  // Weekdays 08:00–17:00 by default.
  await expect(row.getByText('Con horario · 5 días')).toBeVisible();
});
