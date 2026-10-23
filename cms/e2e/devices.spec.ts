import { expect, test } from '@playwright/test';
import { seed, unique } from './api';

/** A secret or key the CMS shows only once: visible, kept open until confirmed. */
async function expectOneTimeSecret(
  page: import('@playwright/test').Page,
  title: string,
) {
  const dialog = page.getByRole('dialog', { name: title });
  await expect(dialog).toBeVisible();
  // 256-bit values as base64url: 43 characters.
  await expect(dialog.locator('code')).toHaveText(/^[A-Za-z0-9_-]{43}$/);
  // Escape doesn't close it: it couldn't be shown again.
  await page.keyboard.press('Escape');
  await expect(dialog).toBeVisible();
  await dialog.getByRole('button', { name: 'Ya lo guardé' }).click();
  await expect(dialog).toBeHidden();
}

test('registers a controller and links it to an actuator, showing each secret once', async ({
  page,
}) => {
  const contractId = await seed.contract(`Torres ${unique()}`);
  await seed.gate(contractId, 'Portón principal');
  await page.goto(`/devices?contract=${contractId}`);

  // Devices only link within one network (ADR-0014); with a single network, new devices
  // start on it.
  await page.getByRole('button', { name: 'Nueva red' }).click();
  const networkForm = page.getByRole('dialog');
  await networkForm.getByLabel('Nombre').fill('Edificio');
  await networkForm.getByLabel('SSID').fill('bluty-devices');
  await networkForm.getByLabel('Contraseña del Wi-Fi').fill('a-wifi-password');
  await networkForm.getByLabel('Máscara de red').fill('255.255.255.0');
  await networkForm.getByLabel('Puerta de enlace').fill('192.168.1.1');
  await networkForm.getByRole('button', { name: 'Crear red' }).click();
  await expect(
    page.getByRole('cell', { name: 'Edificio', exact: true }),
  ).toBeVisible();

  await page.getByRole('button', { name: 'Nuevo controlador' }).click();
  const form = page.getByRole('dialog');
  await form.getByLabel('Nombre').fill('Lobby');
  await form.getByLabel('Dirección IP').fill('192.168.1.10');
  await form.getByRole('button', { name: 'Crear controlador' }).click();
  await expectOneTimeSecret(page, 'Secreto de Lobby');
  await expect(page.getByRole('cell', { name: /^Lobby/ })).toBeVisible();

  // The only free gate is preselected.
  await page.getByRole('button', { name: 'Nuevo actuador' }).click();
  await page
    .getByRole('dialog')
    .getByLabel('Dirección IP')
    .fill('192.168.1.20');
  await page.getByRole('button', { name: 'Instalar actuador' }).click();
  await expect(
    page.getByRole('cell', { name: 'Portón principal', exact: true }),
  ).toBeVisible();

  await page.getByRole('button', { name: 'Acciones de «Lobby»' }).click();
  await page.getByRole('menuitem', { name: 'Actuadores vinculados' }).click();
  await page.getByRole('button', { name: 'Vincular' }).click();
  await expectOneTimeSecret(page, 'Clave del vínculo');
  await expect(
    page
      .getByRole('dialog', { name: 'Actuadores de Lobby' })
      .getByText('Vinculado'),
  ).toBeVisible();
});
