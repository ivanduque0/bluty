import { fireEvent, screen, waitFor, within } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { components } from '@/lib/api/schema';
import { renderWithIntl } from '@/test/render';
import { saveGate } from './gate-actions';
import { GatesSection } from './gates-section';

vi.mock('./gate-actions', () => ({ saveGate: vi.fn(), deleteGate: vi.fn() }));
vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

type Gate = components['schemas']['GateResponseDto'];

const contract = {
  id: 'contract-1',
  timezone: 'America/Bogota',
} as components['schemas']['ContractResponseDto'];

const gate = (name: string, type: Gate['type']): Gate => ({
  id: name,
  contractId: contract.id,
  name,
  type,
  createdAt: '2026-10-01T12:00:00.000Z',
  updatedAt: '2026-10-01T12:00:00.000Z',
});

function renderSection() {
  renderWithIntl(
    <GatesSection
      contract={contract}
      gates={[gate('Garage', 'vehicle'), gate('Lobby', 'pedestrian')]}
    />,
  );
}

const posted = () => Object.fromEntries(vi.mocked(saveGate).mock.calls[0]![1]);

beforeEach(() => {
  vi.clearAllMocks();
  vi.mocked(saveGate).mockResolvedValue({ saved: true });
});

describe('GatesSection', () => {
  it('shows the type of each gate', () => {
    renderSection();

    const row = (name: string) => screen.getByText(name).closest('tr')!;
    expect(within(row('Garage')).getByText('Vehicular')).toBeInTheDocument();
    expect(within(row('Lobby')).getByText('Peatonal')).toBeInTheDocument();
  });

  it('creates a vehicle gate unless the pedestrian type is chosen', async () => {
    renderSection();
    fireEvent.click(screen.getByRole('button', { name: 'Nueva puerta' }));
    expect(screen.getByRole('radio', { name: /Vehicular/ })).toBeChecked();

    fireEvent.change(screen.getByLabelText('Nombre'), {
      target: { value: 'Side door' },
    });
    fireEvent.click(screen.getByRole('radio', { name: /Peatonal/ }));
    fireEvent.click(screen.getByRole('button', { name: 'Crear puerta' }));

    await waitFor(() => expect(saveGate).toHaveBeenCalled());
    expect(posted()).toMatchObject({ name: 'Side door', type: 'pedestrian' });
  });

  it('edits starting from the current type, kept after a failed save', async () => {
    vi.mocked(saveGate).mockResolvedValue({ error: 'taken', value: 'Garage' });
    renderSection();
    fireEvent.keyDown(
      screen.getByRole('button', { name: 'Acciones de «Lobby»' }),
      { key: 'Enter' },
    );
    fireEvent.click(await screen.findByRole('menuitem', { name: 'Editar' }));
    expect(screen.getByRole('radio', { name: /Peatonal/ })).toBeChecked();

    fireEvent.click(screen.getByRole('radio', { name: /Vehicular/ }));
    fireEvent.click(screen.getByRole('button', { name: 'Guardar' }));

    await screen.findByText(
      'Ya hay una puerta con ese nombre en este contrato.',
    );
    expect(posted()).toMatchObject({ gateId: 'Lobby', type: 'vehicle' });
    expect(screen.getByRole('radio', { name: /Vehicular/ })).toBeChecked();
  });
});
