import { expect, test } from '@playwright/test';
import { reportEvents, seed, unique } from './api';

/** A building with María in a unit, and a gate she opened twice. */
async function building() {
  const contractName = `Torres ${unique()}`;
  const contractId = await seed.contract(contractName);
  const unitId = await seed.unit(contractId, 'Apto 4B');
  const gateId = await seed.gate(contractId, 'Portón principal');
  const phone = `0412${String(Date.now()).slice(-7)}`;
  const membershipId = await seed.member(contractId, unitId, {
    fullName: 'María Gómez',
    phone,
    role: 'secondary',
  });
  return { contractId, contractName, unitId, gateId, phone, membershipId };
}

test('finds app users by name without accents, keeping the search box focused', async ({
  page,
}) => {
  const { contractName } = await building();
  await page.goto('/app-users');
  await expect(
    page.getByText('Busca a alguien o elige un contrato'),
  ).toBeVisible();

  // Typed in one go, then more after the first results arrive: no click in between.
  const box = page.getByLabel('Buscar por nombre o teléfono…');
  await box.click();
  await box.pressSequentially('maria', { delay: 30 });
  await expect(page.getByRole('cell', { name: contractName })).toBeVisible();
  await box.pressSequentially(' gom', { delay: 30 });

  await expect(box).toBeFocused();
  await expect(box).toHaveValue('maria gom');
  await expect(page).toHaveURL(/q=maria\+gom/);
  await expect(
    page.getByRole('link', { name: 'Apto 4B' }).first(),
  ).toBeVisible();
});

test("shows a building's access log and narrows it by person", async ({
  page,
}) => {
  const b = await building();
  const snapshot = {
    userFullName: 'María Gómez',
    userPhone: `+58${b.phone.slice(1)}`,
    unitLabel: 'Apto 4B',
    contractName: b.contractName,
    gateName: 'Portón principal',
  };
  await reportEvents(b.phone, [
    {
      gateId: b.gateId,
      membershipId: b.membershipId,
      result: 'granted',
      snapshot,
    },
    {
      gateId: b.gateId,
      membershipId: b.membershipId,
      direction: 'exit',
      result: 'denied',
      reason: 'outside_schedule',
      snapshot,
    },
  ]);

  await page.goto(`/events?contract=${b.contractId}`);
  await expect(page.getByText('2 accesos')).toBeVisible();
  await expect(page.getByText('Fuera de su horario')).toBeVisible();
  await expect(page.getByText('Salida', { exact: true })).toBeVisible();

  await page.getByRole('radio', { name: 'Negados' }).click();
  await expect(page.getByText('1 acceso')).toBeVisible();

  await page.getByLabel('Persona').fill('MARIA');
  await expect(page).toHaveURL(/q=MARIA/);
  await expect(page.getByRole('cell', { name: /María Gómez/ })).toBeVisible();
});
