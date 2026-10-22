import { act, fireEvent, screen, waitFor } from '@testing-library/react';
import { useState } from 'react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { getProvisioning, linkActuator, saveController } from './actions';
import { ControllerFormDialog } from './controller-form-dialog';
import { LinksDialog } from './links-dialog';
import { ProvisioningDialog } from './provisioning-dialog';
import { SecretDialog } from './secret-dialog';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({
  saveController: vi.fn(),
  linkActuator: vi.fn(),
  rotateLinkKey: vi.fn(),
  unlinkActuator: vi.fn(),
  getProvisioning: vi.fn(),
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

describe('ProvisioningDialog', () => {
  const data = {
    controllerId: 'ctl-id',
    secret: 's3cr3t',
    gateIds: ['gate-1', 'gate-2'],
  };
  const command =
    'python tools/provision.py --controller-id ctl-id --secret=s3cr3t --gate gate-1 --gate gate-2 --output ~/nvs.bin';

  function renderDialog(onOpenChange = vi.fn()) {
    return renderWithIntl(
      <ProvisioningDialog
        contractId="c1"
        controller={{ id: 'ctl', name: 'Lobby' }}
        open
        onOpenChange={onOpenChange}
      />,
    );
  }

  async function submit(password: string) {
    fireEvent.change(screen.getByLabelText('Tu contraseña'), {
      target: { value: password },
    });
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Ver datos' }));
    });
  }

  it('asks for the password, then shows the id, the secret, the gates and the command to copy', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ data });
    const writeText = vi.fn(async () => {});
    Object.assign(navigator, { clipboard: { writeText } });
    renderDialog();

    expect(screen.queryByText('s3cr3t')).not.toBeInTheDocument();
    await submit('my password');

    expect(getProvisioning).toHaveBeenCalledWith(
      { contractId: 'c1', controllerId: 'ctl' },
      'my password',
      'es',
    );
    expect(screen.getByText('ctl-id')).toBeInTheDocument();
    expect(screen.getByText('s3cr3t')).toBeInTheDocument();
    expect(screen.getByText('gate-1')).toBeInTheDocument();
    expect(screen.getByText('gate-2')).toBeInTheDocument();
    expect(screen.getByText(command)).toBeInTheDocument();
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Copiar comando' }));
    });
    expect(writeText).toHaveBeenCalledWith(command);
  });

  it('a secret starting with "-" (base64url, 1 in 64) is passed as --secret=…, so argparse reads it as a value', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({
      data: { ...data, secret: '-q9Vf' },
    });
    renderDialog();

    await submit('pw');

    expect(
      screen.getByText(
        'python tools/provision.py --controller-id ctl-id --secret=-q9Vf --gate gate-1 --gate gate-2 --output ~/nvs.bin',
      ),
    ).toBeInTheDocument();
  });

  it('closed while the request is in flight: the answer is dropped, opening again asks for the password', async () => {
    let answer: (value: { data: typeof data }) => void = () => {};
    vi.mocked(getProvisioning).mockReturnValue(
      new Promise((resolve) => {
        answer = resolve;
      }),
    );
    function Harness() {
      const [open, setOpen] = useState(true);
      return (
        <>
          <button type="button" onClick={() => setOpen(true)}>
            reopen
          </button>
          <ProvisioningDialog
            contractId="c1"
            controller={{ id: 'ctl', name: 'Lobby' }}
            open={open}
            onOpenChange={setOpen}
          />
        </>
      );
    }
    renderWithIntl(<Harness />);
    await submit('pw');

    fireEvent.click(screen.getByRole('button', { name: 'Cancelar' }));
    await act(async () => answer({ data }));
    fireEvent.click(screen.getByRole('button', { name: 'reopen' }));

    expect(screen.queryByText('s3cr3t')).not.toBeInTheDocument();
    expect(screen.getByLabelText('Tu contraseña')).toBeInTheDocument();
  });

  it('a wrong password shows under the field and reveals nothing', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ error: 'wrong_password' });
    renderDialog();

    await submit('nope');

    expect(
      screen.getByText('La contraseña no es correcta.'),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Tu contraseña')).toHaveAttribute(
      'aria-invalid',
      'true',
    );
    expect(screen.queryByText('Comando')).not.toBeInTheDocument();
  });

  it('other failures show as an alert', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ error: 'rate_limited' });
    renderDialog();

    await submit('pw');

    expect(screen.getByRole('alert')).toHaveTextContent(
      'Demasiados intentos. Espera un minuto y vuelve a intentarlo.',
    );
  });

  it('without linked actuators it says so instead of giving a command the script would refuse', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({
      data: { ...data, gateIds: [] },
    });
    renderDialog();

    await submit('pw');

    expect(screen.getByText('s3cr3t')).toBeInTheDocument();
    expect(
      screen.getByText(
        'No tiene actuadores vinculados: vincula al menos uno antes de provisionarlo.',
      ),
    ).toBeInTheDocument();
    expect(screen.queryByText('Comando')).not.toBeInTheDocument();
    expect(
      screen.queryByRole('button', { name: 'Copiar comando' }),
    ).not.toBeInTheDocument();
  });

  it('closing forgets the data: opening again asks for the password', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ data });
    function Harness() {
      const [open, setOpen] = useState(true);
      return (
        <>
          <button type="button" onClick={() => setOpen(true)}>
            reopen
          </button>
          <ProvisioningDialog
            contractId="c1"
            controller={{ id: 'ctl', name: 'Lobby' }}
            open={open}
            onOpenChange={setOpen}
          />
        </>
      );
    }
    renderWithIntl(<Harness />);
    await submit('pw');
    expect(screen.getByText('s3cr3t')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: 'Cerrar' }));
    await waitFor(() =>
      expect(screen.queryByText('s3cr3t')).not.toBeInTheDocument(),
    );
    fireEvent.click(screen.getByRole('button', { name: 'reopen' }));

    expect(screen.queryByText('s3cr3t')).not.toBeInTheDocument();
    expect(screen.getByLabelText('Tu contraseña')).toHaveValue('');
  });
});
