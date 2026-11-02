import { screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import type { components } from '@/lib/api/schema';
import { renderWithIntl } from '@/test/render';
import { ControllersSection } from './controllers-section';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({}));

type Controller = components['schemas']['ControllerResponseDto'];

function controller(changes: Partial<Controller>): Controller {
  return {
    id: 'ctl',
    contractId: 'c1',
    name: 'Lobby',
    description: null,
    ipAddress: '192.168.1.10',
    networkId: null,
    bleName: 'BLUTY-1',
    connectivity: 'online',
    thingName: 'bluty-ctl',
    firmwareVersion: '9363cd2',
    status: 'online',
    lastSeenAt: '2026-11-02T05:00:00.000Z',
    rssi: -42,
    createdAt: '2026-10-22T00:00:00.000Z',
    ...changes,
  };
}

function renderSection(controllers: Controller[]) {
  renderWithIntl(
    <ControllersSection
      contractId="c1"
      controllers={controllers}
      actuators={[]}
      networks={[]}
      links={{}}
    />,
  );
}

describe('ControllersSection', () => {
  it('an online controller shows its Wi-Fi signal from the last heartbeat', () => {
    renderSection([controller({})]);

    expect(screen.getByText('En línea')).toBeInTheDocument();
    expect(screen.getByText('Señal: -42 dBm')).toBeInTheDocument();
    expect(screen.getByText('9363cd2')).toBeInTheDocument();
  });

  it('an offline one shows when it was last seen, not a signal it no longer has', () => {
    renderSection([controller({ status: 'offline' })]);

    expect(screen.getByText('Desconectado')).toBeInTheDocument();
    expect(screen.queryByText(/Señal/)).not.toBeInTheDocument();
  });

  it('online without a reported signal shows none', () => {
    renderSection([controller({ rssi: null })]);

    expect(screen.getByText('En línea')).toBeInTheDocument();
    expect(screen.queryByText(/Señal/)).not.toBeInTheDocument();
  });
});
