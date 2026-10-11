import { act, fireEvent, screen, waitFor } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { linkActuator, saveController } from './actions';
import { ControllerFormDialog } from './controller-form-dialog';
import { LinksDialog } from './links-dialog';
import { SecretDialog } from './secret-dialog';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({
  saveController: vi.fn(),
  linkActuator: vi.fn(),
  rotateLinkKey: vi.fn(),
  unlinkActuator: vi.fn(),
}));

beforeEach(() => vi.clearAllMocks());

describe('SecretDialog', () => {
  const secret = {
    title: 'Secreto de Lobby',
    description: 'Cárgalo.',
    value: 's3cr3t',
  };

  it('copies the value and closes only through its button', async () => {
    const writeText = vi.fn(async () => {});
    Object.assign(navigator, { clipboard: { writeText } });
    const onClose = vi.fn();
    renderWithIntl(<SecretDialog secret={secret} onClose={onClose} />);

    expect(screen.getByText('s3cr3t')).toBeInTheDocument();
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Copiar' }));
    });
    expect(writeText).toHaveBeenCalledWith('s3cr3t');
    expect(screen.getByText('Copiado')).toBeInTheDocument();

    // Escape doesn't close it: the secret can't be shown again.
    fireEvent.keyDown(screen.getByRole('dialog'), { key: 'Escape' });
    expect(onClose).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole('button', { name: 'Ya lo guardé' }));
    expect(onClose).toHaveBeenCalled();
  });
});

describe('ControllerFormDialog', () => {
  function renderForm() {
    const onCreated = vi.fn();
    const onOpenChange = vi.fn();
    renderWithIntl(
      <ControllerFormDialog
        contractId="c1"
        onCreated={onCreated}
        open
        onOpenChange={onOpenChange}
      />,
    );
    fireEvent.change(screen.getByLabelText('Nombre'), {
      target: { value: 'Lobby' },
    });
    fireEvent.change(screen.getByLabelText('Dirección IP'), {
      target: { value: '192.168.1.10' },
    });
    return { onCreated, onOpenChange };
  }

  it('hands the new secret over to be shown once', async () => {
    vi.mocked(saveController).mockResolvedValue({
      saved: true,
      secret: 's3cr3t',
    });
    const { onCreated, onOpenChange } = renderForm();

    fireEvent.click(screen.getByRole('button', { name: 'Crear controlador' }));

    await waitFor(() =>
      expect(onCreated).toHaveBeenCalledWith('Lobby', 's3cr3t'),
    );
    expect(onOpenChange).toHaveBeenCalledWith(false);
    const form = vi.mocked(saveController).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      contractId: 'c1',
      name: 'Lobby',
      ipAddress: '192.168.1.10',
      connectivity: 'online',
    });
  });

  it('shows a taken IP under its field, keeping what was typed', async () => {
    vi.mocked(saveController).mockResolvedValue({ taken: ['ipAddress'] });
    const { onCreated } = renderForm();

    fireEvent.click(screen.getByRole('button', { name: 'Crear controlador' }));

    expect(
      await screen.findByText(
        'Esa IP ya la usa otro dispositivo del contrato.',
      ),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Dirección IP')).toHaveValue('192.168.1.10');
    expect(screen.getByLabelText('Nombre')).toHaveValue('Lobby');
    expect(onCreated).not.toHaveBeenCalled();
  });
});

describe('LinksDialog', () => {
  const actuators = [
    { id: 'a1', gateName: 'Portón principal', ipAddress: '192.168.1.20' },
    { id: 'a2', gateName: 'Piscina', ipAddress: '192.168.1.21' },
  ];

  it('links an actuator and shows the pair key once', async () => {
    vi.mocked(linkActuator).mockResolvedValue({ localKey: 'k3y' });
    const onKey = vi.fn();
    renderWithIntl(
      <LinksDialog
        contractId="c1"
        controller={{ id: 'ctl', name: 'Lobby' }}
        actuators={actuators}
        linked={['a1']}
        onKey={onKey}
        open
        onOpenChange={vi.fn()}
      />,
    );

    // Already linked: rotate or unlink. Not linked: link.
    expect(screen.getAllByRole('button', { name: /Rotar clave/ })).toHaveLength(
      1,
    );
    fireEvent.click(screen.getByRole('button', { name: /Vincular/ }));

    await waitFor(() =>
      expect(onKey).toHaveBeenCalledWith(
        expect.objectContaining({ value: 'k3y', title: 'Clave del vínculo' }),
      ),
    );
    expect(linkActuator).toHaveBeenCalledWith(
      { contractId: 'c1', controllerId: 'ctl', actuatorId: 'a2' },
      'es',
    );
  });
});
