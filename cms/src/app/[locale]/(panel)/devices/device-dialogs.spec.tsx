import { act, fireEvent, screen, waitFor } from '@testing-library/react';
import { useState } from 'react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { toast } from 'sonner';
import { renderWithIntl } from '@/test/render';
import {
  getActuatorProvisioning,
  getProvisioning,
  linkActuator,
  saveActuator,
  saveController,
} from './actions';
import { ActuatorFormDialog } from './actuators-section';
import { ActuatorProvisioningDialog } from './actuator-provisioning-dialog';
import { ControllerFormDialog } from './controller-form-dialog';
import { LinksDialog, type ActuatorOption } from './links-dialog';
import { ProvisioningDialog } from './provisioning-dialog';
import { SecretDialog } from './secret-dialog';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({
  saveController: vi.fn(),
  saveActuator: vi.fn(),
  getActuatorProvisioning: vi.fn(),
  linkActuator: vi.fn(),
  rotateLinkKey: vi.fn(),
  unlinkActuator: vi.fn(),
  getProvisioning: vi.fn(),
}));

beforeEach(() => vi.clearAllMocks());

const networks = [
  { id: 'net-1', name: 'Edificio' },
  { id: 'net-2', name: 'Piscina' },
];

/** Picks an option of the network dropdown. */
function chooseNetwork(name: string) {
  fireEvent.click(screen.getByLabelText('Red'));
  fireEvent.click(screen.getByRole('option', { name }));
}

/** The dialogs are portaled: their hidden inputs are outside the render container. */
function networkInput() {
  return document.querySelector('input[name="networkId"]');
}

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
        networks={networks}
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

  it('sends the chosen network, "Sin red" being empty', async () => {
    vi.mocked(saveController).mockResolvedValue({ saved: true, secret: 's' });
    renderForm();

    expect(screen.getByLabelText('Red')).toHaveTextContent('Sin red');
    chooseNetwork('Edificio');
    fireEvent.click(screen.getByRole('button', { name: 'Crear controlador' }));

    await waitFor(() => expect(saveController).toHaveBeenCalled());
    const form = vi.mocked(saveController).mock.calls[0]![1];
    expect(form.get('networkId')).toBe('net-1');
  });

  it("editing starts on the controller's network", () => {
    renderWithIntl(
      <ControllerFormDialog
        contractId="c1"
        networks={networks}
        controller={{
          id: 'ctl',
          contractId: 'c1',
          name: 'Lobby',
          description: null,
          ipAddress: '192.168.1.10',
          networkId: 'net-2',
          bleName: 'BLUTY-1',
          connectivity: 'online',
          thingName: null,
          firmwareVersion: null,
          status: 'offline',
          lastSeenAt: null,
          rssi: null,
          createdAt: '2026-10-22T00:00:00.000Z',
        }}
        open
        onOpenChange={vi.fn()}
      />,
    );

    expect(screen.getByLabelText('Red')).toHaveTextContent('Piscina');
    expect(networkInput()).toHaveValue('net-2');
  });

  it.each([
    [
      { outside: true as const },
      'Dirección IP',
      'Esa IP no está dentro de la red elegida, o es su puerta de enlace.',
    ],
    [
      { network: 'linked' as const },
      'Red',
      'Está vinculado a otros dispositivos: desvincúlalo antes de cambiarlo de red.',
    ],
    [{ network: 'not_found' as const }, 'Red', 'Esa red ya no existe.'],
  ])('shows %o under its field', async (state, label, message) => {
    vi.mocked(saveController).mockResolvedValue(state);
    renderForm();

    fireEvent.click(screen.getByRole('button', { name: 'Crear controlador' }));

    expect(await screen.findByText(message)).toBeInTheDocument();
    expect(screen.getByLabelText(label)).toHaveAttribute(
      'aria-invalid',
      'true',
    );
  });
});

describe('ActuatorFormDialog', () => {
  const gate = {
    id: 'gate-1',
    contractId: 'c1',
    name: 'Portón principal',
  } as never;

  it('installs on a free gate, sending the chosen network', async () => {
    vi.mocked(saveActuator).mockResolvedValue({ saved: true });
    renderWithIntl(
      <ActuatorFormDialog
        contractId="c1"
        freeGates={[gate]}
        networks={networks}
        open
        onOpenChange={vi.fn()}
      />,
    );

    fireEvent.change(screen.getByLabelText('Dirección IP'), {
      target: { value: '192.168.1.20' },
    });
    chooseNetwork('Piscina');
    fireEvent.click(screen.getByRole('button', { name: 'Instalar actuador' }));

    await waitFor(() => expect(saveActuator).toHaveBeenCalled());
    const form = vi.mocked(saveActuator).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      contractId: 'c1',
      gateId: 'gate-1',
      ipAddress: '192.168.1.20',
      networkId: 'net-2',
    });
  });

  it('edits the IP and the network of an installed one; an IP outside it shows under the IP', async () => {
    vi.mocked(saveActuator).mockResolvedValue({ outside: true });
    renderWithIntl(
      <ActuatorFormDialog
        contractId="c1"
        actuator={{
          id: 'act',
          contractId: 'c1',
          gateId: 'gate-1',
          ipAddress: '192.168.1.20',
          networkId: 'net-1',
          firmwareVersion: null,
          createdAt: '2026-10-22T00:00:00.000Z',
        }}
        gateName="Portón principal"
        networks={networks}
        open
        onOpenChange={vi.fn()}
      />,
    );

    expect(networkInput()).toHaveValue('net-1');
    expect(screen.getByLabelText('Dirección IP')).toHaveValue('192.168.1.20');
    fireEvent.click(screen.getByRole('button', { name: 'Guardar' }));

    expect(
      await screen.findByText(
        'Esa IP no está dentro de la red elegida, o es su puerta de enlace.',
      ),
    ).toBeInTheDocument();
    const form = vi.mocked(saveActuator).mock.calls[0]![1];
    expect(form.get('actuatorId')).toBe('act');
  });
});

describe('LinksDialog', () => {
  const onNet1 = { networkId: 'net-1', networkName: 'Edificio' };
  const actuators = [
    {
      id: 'a1',
      gateName: 'Portón principal',
      ipAddress: '192.168.1.20',
      ...onNet1,
    },
    { id: 'a2', gateName: 'Piscina', ipAddress: '192.168.1.21', ...onNet1 },
  ];

  function renderLinks(
    controllerNetworkId: string | null,
    options: ActuatorOption[] = actuators,
    onKey = vi.fn(),
  ) {
    return renderWithIntl(
      <LinksDialog
        contractId="c1"
        controller={{
          id: 'ctl',
          name: 'Lobby',
          networkId: controllerNetworkId,
        }}
        actuators={options}
        linked={[]}
        onKey={onKey}
        open
        onOpenChange={vi.fn()}
      />,
    );
  }

  it("only actuators on the controller's network can be linked; the others say why", () => {
    renderLinks('net-1', [
      actuators[0]!,
      {
        id: 'a3',
        gateName: 'Garaje',
        ipAddress: '10.0.0.5',
        networkId: 'net-2',
        networkName: 'Piscina',
      },
      {
        id: 'a4',
        gateName: 'Bodega',
        ipAddress: '192.168.1.30',
        networkId: null,
        networkName: null,
      },
    ]);

    const buttons = screen.getAllByRole('button', { name: /Vincular/ });
    expect(buttons.map((button) => button.hasAttribute('disabled'))).toEqual([
      false,
      true,
      true,
    ]);
    expect(screen.getByText('En otra red: «Piscina»')).toBeInTheDocument();
    expect(screen.getByText('Sin red')).toBeInTheDocument();
  });

  it('a controller without a network says so and links nothing', () => {
    renderLinks(null);

    expect(
      screen.getByText(
        'Este controlador no tiene red: edítalo y asígnale una para poder vincularlo.',
      ),
    ).toBeInTheDocument();
    for (const button of screen.getAllByRole('button', { name: /Vincular/ })) {
      expect(button).toBeDisabled();
    }
  });

  it('maps a link refused for being on different networks', async () => {
    vi.mocked(linkActuator).mockResolvedValue({ error: 'different_network' });
    renderLinks('net-1');

    await act(async () => {
      fireEvent.click(screen.getAllByRole('button', { name: /Vincular/ })[0]!);
    });

    expect(toast.error).toHaveBeenCalledWith(
      'Están en redes distintas: solo se vinculan dispositivos de la misma red.',
    );
  });

  it('links an actuator and shows the pair key once', async () => {
    vi.mocked(linkActuator).mockResolvedValue({ localKey: 'k3y' });
    const onKey = vi.fn();
    renderWithIntl(
      <LinksDialog
        contractId="c1"
        controller={{ id: 'ctl', name: 'Lobby', networkId: 'net-1' }}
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
    connectivity: 'online' as const,
    gateIds: ['gate-1', 'gate-2'],
    ipAddress: '192.168.1.10',
    network: {
      ssid: 'bluty-building',
      password: 'wifi-pass',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    },
    actuators: [
      {
        actuatorId: 'act-1',
        gateId: 'gate-1',
        ipAddress: '192.168.1.20',
        localKey: 'key-1',
      },
      {
        actuatorId: 'act-2',
        gateId: 'gate-2',
        ipAddress: '192.168.1.21',
        localKey: 'key-2',
      },
    ],
  };
  // Online: the MQTT flags too, with the files docker/mosquitto/certs.sh made for this controller.
  const command =
    'pbpaste | python tools/provision.py --output ~/nvs.bin' +
    ' --broker mqtts://<this-computer-ip>:8883' +
    ' --ca ../../docker/mosquitto/certs/ca.crt' +
    ' --cert ../../docker/mosquitto/certs/ctl-id.crt' +
    ' --key ../../docker/mosquitto/certs/ctl-id.key';

  function renderDialog(onOpenChange = vi.fn()) {
    return renderWithIntl(
      <ProvisioningDialog
        contractId="c1"
        controller={{ id: 'ctl', name: 'Lobby' }}
        actuatorNames={{ 'act-1': 'Portón principal' }}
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

  it('asks for the password, then shows the id, the secret, the gates and copies the data as JSON for the script', async () => {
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
    expect(screen.getAllByText('gate-1').length).toBeGreaterThan(0);
    expect(screen.getAllByText('gate-2').length).toBeGreaterThan(0);
    expect(screen.getByText(command)).toBeInTheDocument();
    expect(
      screen.getByText(
        'Copia los datos y luego, en firmware/controller, ejecuta:',
      ),
    ).toBeInTheDocument();
    expect(
      screen.getByText(
        'Es un controlador en línea: antes, en la raíz del repositorio, crea su certificado con docker/mosquitto/certs.sh client ctl-id y agrega la IP de este computador al certificado del broker con docker/mosquitto/certs.sh broker <this-computer-ip>, y reemplaza <this-computer-ip> por esa IP en los dos comandos (firmware/FLASHING.md).',
      ),
    ).toBeInTheDocument();
    expect(
      screen.getByText(/xclip -selection clipboard -o/),
    ).toBeInTheDocument();
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Copiar datos' }));
    });
    expect(writeText).toHaveBeenCalledTimes(1);
    expect(writeText).toHaveBeenCalledWith(JSON.stringify(data, null, 2));
    expect(
      screen.getByRole('button', { name: 'Datos copiados' }),
    ).toBeInTheDocument();
  });

  it('a ble_only controller gets the command without MQTT, which the script would refuse for it', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({
      data: { ...data, connectivity: 'ble_only' },
    });
    renderDialog();

    await submit('pw');

    expect(
      screen.getByText(
        'pbpaste | python tools/provision.py --output ~/nvs.bin',
      ),
    ).toBeInTheDocument();
    expect(screen.queryByText(/certs\.sh/)).not.toBeInTheDocument();
  });

  it('also shows its IP, its network and each actuator with its pair key, every value copyable', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ data });
    const writeText = vi.fn(async () => {});
    Object.assign(navigator, { clipboard: { writeText } });
    renderDialog();

    await submit('pw');

    for (const value of [
      '192.168.1.10',
      'bluty-building',
      'wifi-pass',
      '255.255.255.0',
      '192.168.1.1',
      '192.168.1.20',
      'key-1',
      '192.168.1.21',
      'key-2',
    ]) {
      expect(screen.getByText(value)).toBeInTheDocument();
    }
    // The gate's name when the page knows it; the actuator id otherwise.
    expect(screen.getByText('Portón principal')).toBeInTheDocument();
    expect(screen.getByText('act-2')).toBeInTheDocument();
    // Each actuator's gate id, besides the gates list.
    expect(screen.getAllByText('gate-1')).toHaveLength(2);
    expect(screen.getAllByText('gate-2')).toHaveLength(2);
    await act(async () => {
      fireEvent.click(
        screen.getByRole('button', { name: 'Copiar Contraseña del Wi-Fi' }),
      );
    });
    expect(writeText).toHaveBeenCalledWith('wifi-pass');
    await act(async () => {
      fireEvent.click(
        screen.getAllByRole('button', { name: 'Copiar Clave del vínculo' })[1]!,
      );
    });
    expect(writeText).toHaveBeenCalledWith('key-2');
  });

  it('a controller without a network: tells to assign one first', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ error: 'without_network' });
    renderDialog();

    await submit('pw');

    expect(screen.getByRole('alert')).toHaveTextContent(
      'No tiene red asignada: edítalo y asígnale una antes de provisionarlo.',
    );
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
    expect(screen.queryByText(command)).not.toBeInTheDocument();
  });

  it('other failures show as an alert', async () => {
    vi.mocked(getProvisioning).mockResolvedValue({ error: 'rate_limited' });
    renderDialog();

    await submit('pw');

    expect(screen.getByRole('alert')).toHaveTextContent(
      'Demasiados intentos. Espera un minuto y vuelve a intentarlo.',
    );
  });

  it('an action that throws shows as unavailable instead of staying pending', async () => {
    vi.mocked(getProvisioning).mockRejectedValue(new Error('offline'));
    renderDialog();

    await submit('pw');

    expect(screen.getByRole('alert')).toHaveTextContent(
      'No se pudo completar. Intenta de nuevo.',
    );
    expect(screen.getByRole('button', { name: 'Ver datos' })).toBeEnabled();
  });

  it('without linked actuators it says so instead of giving data the script would refuse', async () => {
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
    expect(screen.queryByText(command)).not.toBeInTheDocument();
    expect(
      screen.queryByRole('button', { name: 'Copiar datos' }),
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

describe('ActuatorProvisioningDialog', () => {
  const data = {
    actuatorId: 'act-id',
    ipAddress: '192.168.1.20',
    network: {
      ssid: 'bluty-building',
      password: 'wifi-pass',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    },
    controllers: [
      { controllerId: 'ctl-1', ipAddress: '192.168.1.10', localKey: 'key-1' },
    ],
  };

  function Harness() {
    const [open, setOpen] = useState(true);
    return (
      <>
        <button type="button" onClick={() => setOpen(true)}>
          reopen
        </button>
        <ActuatorProvisioningDialog
          contractId="c1"
          actuator={{ id: 'act', gateName: 'Portón principal' }}
          controllerNames={{ 'ctl-1': 'Lobby' }}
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
      fireEvent.click(screen.getByRole('button', { name: 'Ver datos' }));
    });
  }

  it('asks for the password, then shows its id, IP, network and controllers with their keys', async () => {
    vi.mocked(getActuatorProvisioning).mockResolvedValue({ data });
    const writeText = vi.fn(async () => {});
    Object.assign(navigator, { clipboard: { writeText } });
    renderWithIntl(<Harness />);

    expect(screen.queryByText('wifi-pass')).not.toBeInTheDocument();
    await submit('my password');

    expect(getActuatorProvisioning).toHaveBeenCalledWith(
      { contractId: 'c1', actuatorId: 'act' },
      'my password',
      'es',
    );
    for (const value of [
      'act-id',
      '192.168.1.20',
      'bluty-building',
      'wifi-pass',
      '255.255.255.0',
      '192.168.1.1',
      'Lobby',
      '192.168.1.10',
      'key-1',
    ]) {
      expect(screen.getByText(value)).toBeInTheDocument();
    }
  });

  it('copies the data as JSON for the actuator script and shows the command to run after it', async () => {
    vi.mocked(getActuatorProvisioning).mockResolvedValue({ data });
    const writeText = vi.fn(async () => {});
    Object.assign(navigator, { clipboard: { writeText } });
    renderWithIntl(<Harness />);
    await submit('pw');

    expect(
      screen.getByText(
        'pbpaste | python tools/provision.py --output ~/nvs.bin',
      ),
    ).toBeInTheDocument();
    expect(
      screen.getByText(
        'Copia los datos y luego, en firmware/actuator, ejecuta:',
      ),
    ).toBeInTheDocument();
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Copiar datos' }));
    });
    expect(writeText).toHaveBeenCalledWith(JSON.stringify(data, null, 2));
  });

  it('without linked controllers it says so instead of giving data the script would refuse', async () => {
    vi.mocked(getActuatorProvisioning).mockResolvedValue({
      data: { ...data, controllers: [] },
    });
    renderWithIntl(<Harness />);
    await submit('pw');

    expect(
      screen.getByText(
        'Ningún controlador está vinculado a este actuador todavía.',
      ),
    ).toBeInTheDocument();
    expect(
      screen.queryByRole('button', { name: 'Copiar datos' }),
    ).not.toBeInTheDocument();
    expect(
      screen.queryByText(
        'pbpaste | python tools/provision.py --output ~/nvs.bin',
      ),
    ).not.toBeInTheDocument();
  });

  it('closing forgets the data: opening again asks for the password', async () => {
    vi.mocked(getActuatorProvisioning).mockResolvedValue({ data });
    renderWithIntl(<Harness />);
    await submit('pw');

    fireEvent.click(screen.getByRole('button', { name: 'Cerrar' }));
    await waitFor(() =>
      expect(screen.queryByText('wifi-pass')).not.toBeInTheDocument(),
    );
    fireEvent.click(screen.getByRole('button', { name: 'reopen' }));

    expect(screen.getByLabelText('Tu contraseña')).toHaveValue('');
  });

  it('a wrong password shows under the field; no network as an alert', async () => {
    vi.mocked(getActuatorProvisioning).mockResolvedValue({
      error: 'wrong_password',
    });
    renderWithIntl(<Harness />);
    await submit('nope');
    expect(
      screen.getByText('La contraseña no es correcta.'),
    ).toBeInTheDocument();

    vi.mocked(getActuatorProvisioning).mockResolvedValue({
      error: 'without_network',
    });
    await submit('pw');
    expect(screen.getByRole('alert')).toHaveTextContent(
      'No tiene red asignada: edítalo y asígnale una antes de provisionarlo.',
    );
  });
});
