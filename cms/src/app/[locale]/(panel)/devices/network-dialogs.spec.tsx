import {
  act,
  fireEvent,
  screen,
  waitFor,
  within,
} from '@testing-library/react';
import { useState } from 'react';
import { toast } from 'sonner';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { deleteNetwork, getNetworkPassword, saveNetwork } from './actions';
import { NetworkFormDialog } from './network-form-dialog';
import { NetworkPasswordDialog } from './network-password-dialog';
import { NetworksSection } from './networks-section';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({
  saveNetwork: vi.fn(),
  deleteNetwork: vi.fn(),
  getNetworkPassword: vi.fn(),
}));

beforeEach(() => vi.clearAllMocks());

const network = {
  id: 'net-1',
  contractId: 'c1',
  name: 'Edificio',
  ssid: 'bluty-building',
  netmask: '255.255.255.0',
  gateway: '192.168.1.1',
  createdAt: '2026-10-22T00:00:00.000Z',
  updatedAt: '2026-10-22T00:00:00.000Z',
};

describe('NetworksSection', () => {
  it('lists each network with its settings and how many devices are anchored to it', () => {
    renderWithIntl(
      <NetworksSection
        contractId="c1"
        networks={[
          network,
          { ...network, id: 'net-2', name: 'Piscina', ssid: 'pool' },
        ]}
        deviceNetworkIds={['net-1', 'net-1', null, 'net-1']}
      />,
    );

    const [, first, second] = screen.getAllByRole('row');
    expect(first).toHaveTextContent('Edificio');
    expect(first).toHaveTextContent('bluty-building');
    expect(first).toHaveTextContent('255.255.255.0');
    expect(first).toHaveTextContent('192.168.1.1');
    expect(within(first!).getByText('3')).toBeInTheDocument();
    expect(second).toHaveTextContent('Piscina');
    expect(within(second!).getByText('0')).toBeInTheDocument();
  });

  it('says how to start when the contract has no networks', () => {
    renderWithIntl(
      <NetworksSection contractId="c1" networks={[]} deviceNetworkIds={[]} />,
    );

    expect(screen.getByText('No hay redes')).toBeInTheDocument();
  });

  it('explains why a network with devices can not be deleted', async () => {
    vi.mocked(deleteNetwork).mockResolvedValue('in_use');
    renderWithIntl(
      <NetworksSection
        contractId="c1"
        networks={[network]}
        deviceNetworkIds={['net-1']}
      />,
    );

    fireEvent.keyDown(
      screen.getByRole('button', { name: 'Acciones de «Edificio»' }),
      { key: 'Enter' },
    );
    fireEvent.click(await screen.findByRole('menuitem', { name: 'Eliminar' }));
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Eliminar red' }));
    });

    expect(deleteNetwork).toHaveBeenCalledWith(
      { contractId: 'c1', networkId: 'net-1' },
      'es',
    );
    expect(toast.error).toHaveBeenCalledWith(
      'Hay dispositivos anclados a esta red: desvincúlalos y pásalos a otra red (o a «Sin red») antes de eliminarla.',
    );
  });
});

describe('NetworkFormDialog', () => {
  const fill = (label: string, value: string) =>
    fireEvent.change(screen.getByLabelText(label), { target: { value } });

  it('adds a network with every field, and closes', async () => {
    vi.mocked(saveNetwork).mockResolvedValue({ saved: true });
    const onOpenChange = vi.fn();
    renderWithIntl(
      <NetworkFormDialog contractId="c1" open onOpenChange={onOpenChange} />,
    );

    fill('Nombre', 'Edificio');
    fill('SSID', 'bluty-building');
    fill('Contraseña del Wi-Fi', 'correct horse');
    fill('Máscara de red', '255.255.255.0');
    fill('Puerta de enlace', '192.168.1.1');
    fireEvent.click(screen.getByRole('button', { name: 'Crear red' }));

    await waitFor(() => expect(onOpenChange).toHaveBeenCalledWith(false));
    const form = vi.mocked(saveNetwork).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      contractId: 'c1',
      name: 'Edificio',
      ssid: 'bluty-building',
      password: 'correct horse',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    });
    expect(form.has('networkId')).toBe(false);
  });

  it('edits one: fields filled in, the password empty to keep the current one', async () => {
    vi.mocked(saveNetwork).mockResolvedValue({ saved: true });
    renderWithIntl(
      <NetworkFormDialog
        contractId="c1"
        network={network}
        open
        onOpenChange={vi.fn()}
      />,
    );

    expect(screen.getByLabelText('SSID')).toHaveValue('bluty-building');
    expect(screen.getByLabelText('Contraseña del Wi-Fi')).toHaveValue('');
    expect(
      screen.getByText('Déjala vacía para mantener la actual.'),
    ).toBeInTheDocument();
    fireEvent.click(screen.getByRole('button', { name: 'Guardar cambios' }));

    await waitFor(() => expect(saveNetwork).toHaveBeenCalled());
    const form = vi.mocked(saveNetwork).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      networkId: 'net-1',
      name: 'Edificio',
      password: '',
    });
    expect(toast.success).toHaveBeenCalledWith('Red actualizada.');
  });

  it.each([
    [
      { taken: true as const },
      'Nombre',
      'Ya hay una red con ese nombre en este contrato.',
    ],
    [
      { invalid: ['netmask' as const] },
      'Máscara de red',
      'Escribe una máscara válida, por ejemplo 255.255.255.0.',
    ],
    [
      { invalid: ['gateway' as const] },
      'Puerta de enlace',
      'Escribe una IPv4 de la red que define la máscara, por ejemplo 192.168.1.1.',
    ],
    [
      { devicesOutside: true as const },
      'Máscara de red',
      'Con estos valores, algunos dispositivos de la red quedarían con su IP fuera de ella. Cambia sus IPs primero.',
    ],
  ])('shows %o under its field', async (state, label, message) => {
    vi.mocked(saveNetwork).mockResolvedValue(state);
    renderWithIntl(
      <NetworkFormDialog
        contractId="c1"
        network={network}
        open
        onOpenChange={vi.fn()}
      />,
    );

    fireEvent.click(screen.getByRole('button', { name: 'Guardar cambios' }));

    expect(await screen.findByText(message)).toBeInTheDocument();
    expect(screen.getByLabelText(label)).toHaveAttribute(
      'aria-invalid',
      'true',
    );
  });
});

describe('NetworkPasswordDialog', () => {
  function Harness() {
    const [open, setOpen] = useState(true);
    return (
      <>
        <button type="button" onClick={() => setOpen(true)}>
          reopen
        </button>
        <NetworkPasswordDialog
          contractId="c1"
          network={network}
          open={open}
          onOpenChange={setOpen}
        />
      </>
    );
  }

  async function submit(password: string) {
    fireEvent.change(screen.getByLabelText('Tu contraseña'), {
      target: { value: password },
    });
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Ver contraseña' }));
    });
  }

  it('asks for the user password, then shows the Wi-Fi one to copy', async () => {
    vi.mocked(getNetworkPassword).mockResolvedValue({
      data: { password: 'wifi-pass' },
    });
    const writeText = vi.fn(async () => {});
    Object.assign(navigator, { clipboard: { writeText } });
    renderWithIntl(<Harness />);

    expect(screen.queryByText('wifi-pass')).not.toBeInTheDocument();
    await submit('my password');

    expect(getNetworkPassword).toHaveBeenCalledWith(
      { contractId: 'c1', networkId: 'net-1' },
      'my password',
      'es',
    );
    expect(screen.getByText('wifi-pass')).toBeInTheDocument();
    await act(async () => {
      fireEvent.click(
        screen.getByRole('button', { name: 'Copiar Contraseña del Wi-Fi' }),
      );
    });
    expect(writeText).toHaveBeenCalledWith('wifi-pass');
  });

  it('closing forgets it: opening again asks for the password', async () => {
    vi.mocked(getNetworkPassword).mockResolvedValue({
      data: { password: 'wifi-pass' },
    });
    renderWithIntl(<Harness />);
    await submit('pw');

    fireEvent.click(screen.getByRole('button', { name: 'Cerrar' }));
    await waitFor(() =>
      expect(screen.queryByText('wifi-pass')).not.toBeInTheDocument(),
    );
    fireEvent.click(screen.getByRole('button', { name: 'reopen' }));

    expect(screen.queryByText('wifi-pass')).not.toBeInTheDocument();
    expect(screen.getByLabelText('Tu contraseña')).toHaveValue('');
  });

  it('closed while the request is in flight: the answer is dropped', async () => {
    let answer: (value: { data: { password: string } }) => void = () => {};
    vi.mocked(getNetworkPassword).mockReturnValue(
      new Promise((resolve) => {
        answer = resolve;
      }),
    );
    renderWithIntl(<Harness />);
    await submit('pw');

    fireEvent.click(screen.getByRole('button', { name: 'Cancelar' }));
    await act(async () => answer({ data: { password: 'wifi-pass' } }));
    fireEvent.click(screen.getByRole('button', { name: 'reopen' }));

    expect(screen.queryByText('wifi-pass')).not.toBeInTheDocument();
    expect(screen.getByLabelText('Tu contraseña')).toBeInTheDocument();
  });

  it('a wrong password shows under the field; the rate limit as an alert', async () => {
    vi.mocked(getNetworkPassword).mockResolvedValue({
      error: 'wrong_password',
    });
    renderWithIntl(<Harness />);
    await submit('nope');

    expect(
      screen.getByText('La contraseña no es correcta.'),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Tu contraseña')).toHaveAttribute(
      'aria-invalid',
      'true',
    );

    vi.mocked(getNetworkPassword).mockResolvedValue({ error: 'rate_limited' });
    await submit('again');
    expect(screen.getByRole('alert')).toHaveTextContent(
      'Demasiados intentos. Espera un minuto y vuelve a intentarlo.',
    );
  });
});
