import {
  act,
  fireEvent,
  screen,
  waitFor,
  within,
} from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { loadMoreEvents, type EventPage } from './actions';
import { SEARCH_DEBOUNCE_MS } from '@/hooks/use-debounced-search';
import { EventsFilters } from './events-filters';
import { EventsTable } from './events-table';

const replace = vi.fn();
vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({ loadMoreEvents: vi.fn() }));
vi.mock('@/i18n/navigation', () => ({ useRouter: () => ({ replace }) }));

// Not the panel's default zone (America/Caracas), so the contract's zone has to be used.
const contract = { id: 'c1', timezone: 'Asia/Tokyo' };

function event(
  id: string,
  overrides: Partial<EventPage['items'][number]> = {},
) {
  return {
    id,
    gateId: 'g1',
    membershipId: 'm1',
    channel: 'ble' as const,
    direction: 'entry' as const,
    result: 'granted' as const,
    reason: null,
    // 02:30 UTC: 11:30 on the 12th in Tokyo, but 22:30 on the 11th in Caracas.
    occurredAt: '2026-10-12T02:30:00Z',
    receivedAt: '2026-10-12T02:30:05Z',
    reportedByApp: true,
    reportedByDevice: true,
    snapshotFromApp: true,
    snapshot: {
      userFullName: 'María Gómez',
      userPhone: '+584121234567',
      unitLabel: 'Apto 4B',
      contractName: 'Torres del Parque',
      gateName: 'Portón principal',
    },
    ...overrides,
  };
}

beforeEach(() => vi.clearAllMocks());

describe('EventsTable', () => {
  it("shows who, where and when, in the building's time zone", () => {
    renderWithIntl(
      <EventsTable
        contract={contract}
        filters={{}}
        firstPage={{ items: [event('e1')], nextCursor: null }}
      />,
    );

    expect(screen.getByText('María Gómez')).toBeInTheDocument();
    expect(screen.getByText('Apto 4B')).toBeInTheDocument();
    expect(screen.getByText('Portón principal')).toBeInTheDocument();
    expect(screen.getByText(/12 oct 2026.*11:30/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Cargar más' })).toBeNull();
  });

  it('explains denials, and shows unknown reasons as they come', () => {
    renderWithIntl(
      <EventsTable
        contract={contract}
        filters={{}}
        firstPage={{
          items: [
            event('e1', { result: 'denied', reason: 'outside_schedule' }),
            event('e2', { result: 'failed', reason: 'brand_new_reason' }),
          ],
          nextCursor: null,
        }}
      />,
    );

    expect(screen.getByText('Fuera de su horario')).toBeInTheDocument();
    expect(screen.getByText('brand_new_reason')).toBeInTheDocument();
  });

  it('explains what only the app can find', () => {
    renderWithIntl(
      <EventsTable
        contract={contract}
        filters={{}}
        firstPage={{
          items: [
            event('e1', { result: 'denied', reason: 'unknown_time_zone' }),
            event('e2', { result: 'denied', reason: 'not_in_synced_data' }),
            event('e3', { result: 'failed', reason: 'missing_key' }),
            event('e4', { result: 'failed', reason: 'invalid_key' }),
          ],
          nextCursor: null,
        }}
      />,
    );

    expect(
      screen.getByText('La app no reconoció la zona horaria del contrato'),
    ).toBeInTheDocument();
    expect(
      screen.getByText(
        'La app no tenía esta puerta o este miembro en sus datos',
      ),
    ).toBeInTheDocument();
    expect(
      screen.getByText('El teléfono no tenía la clave del controlador'),
    ).toBeInTheDocument();
    expect(
      screen.getByText('La clave del controlador en el teléfono no era válida'),
    ).toBeInTheDocument();
  });

  it('shows whether each access was an entry or an exit, and a dash when unknown', () => {
    renderWithIntl(
      <EventsTable
        contract={contract}
        filters={{}}
        firstPage={{
          items: [
            event('e1', { direction: 'entry' }),
            event('e2', { direction: 'exit' }),
            event('e3', { direction: null }),
          ],
          nextCursor: null,
        }}
      />,
    );

    const rows = screen.getAllByRole('row').slice(1);
    expect(screen.getByRole('columnheader', { name: 'Sentido' })).toBeVisible();
    expect(within(rows[0]).getByText('Entrada')).toBeInTheDocument();
    expect(within(rows[1]).getByText('Salida')).toBeInTheDocument();
    expect(within(rows[2]).getByText('—')).toBeInTheDocument();
    expect(within(rows[2]).queryByText(/Entrada|Salida/)).toBeNull();
  });

  it('loads the next page with the same filters and appends it', async () => {
    vi.mocked(loadMoreEvents).mockResolvedValue({
      page: {
        items: [
          event('e2', {
            snapshot: { ...event('x').snapshot, userFullName: 'Luis Pérez' },
          }),
        ],
        nextCursor: null,
      },
    });
    renderWithIntl(
      <EventsTable
        contract={contract}
        filters={{ result: 'granted' }}
        firstPage={{ items: [event('e1')], nextCursor: 'next-1' }}
      />,
    );

    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Cargar más' }));
    });

    await waitFor(() =>
      expect(screen.getByText('Luis Pérez')).toBeInTheDocument(),
    );
    expect(loadMoreEvents).toHaveBeenCalledWith(
      contract,
      { result: 'granted' },
      'next-1',
      'es',
    );
    expect(screen.getByText('María Gómez')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Cargar más' })).toBeNull();
  });
});

describe('EventsFilters', () => {
  it('writes the filters to the URL, keeping the contract', () => {
    renderWithIntl(
      <EventsFilters
        contractId="c1"
        filters={{ result: 'denied' }}
        gates={[]}
        units={[]}
      />,
    );

    fireEvent.change(screen.getByLabelText('Desde'), {
      target: { value: '2026-10-01' },
    });

    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1', result: 'denied', from: '2026-10-01' },
    });
  });

  const directionGroup = () =>
    screen.getByRole('radiogroup', { name: 'Sentido' });

  it('filters by direction', () => {
    renderWithIntl(
      <EventsFilters
        contractId="c1"
        filters={{ result: 'denied' }}
        gates={[]}
        units={[]}
      />,
    );

    fireEvent.click(
      within(directionGroup()).getByRole('radio', { name: 'Salidas' }),
    );

    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1', result: 'denied', direction: 'exit' },
    });
  });

  it('marks the chosen direction, and goes back to all of them', () => {
    renderWithIntl(
      <EventsFilters
        contractId="c1"
        filters={{ result: 'denied', direction: 'exit' }}
        gates={[]}
        units={[]}
      />,
    );

    expect(
      within(directionGroup()).getByRole('radio', { name: 'Salidas' }),
    ).toHaveAttribute('aria-checked', 'true');

    fireEvent.click(
      within(directionGroup()).getByRole('radio', { name: 'Todos' }),
    );

    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1', result: 'denied' },
    });
  });

  it('clears every filter at once', () => {
    renderWithIntl(
      <EventsFilters
        contractId="c1"
        filters={{ result: 'denied', fromDay: '2026-10-01' }}
        gates={[]}
        units={[]}
      />,
    );

    fireEvent.click(screen.getByRole('button', { name: /Quitar filtros/ }));

    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1' },
    });
  });
});

describe('EventsFilters search', () => {
  const renderFilters = (filters = {}) =>
    renderWithIntl(
      <EventsFilters contractId="c1" filters={filters} gates={[]} units={[]} />,
    );
  const type = (value: string) =>
    fireEvent.change(screen.getByLabelText('Persona'), { target: { value } });

  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('searches once typing stops, not on every keystroke', () => {
    renderFilters();

    type('ma');
    type('mar');
    type('marí');
    act(() => vi.advanceTimersByTime(SEARCH_DEBOUNCE_MS - 1));
    expect(replace).not.toHaveBeenCalled();
    act(() => vi.advanceTimersByTime(1));

    expect(replace).toHaveBeenCalledTimes(1);
    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1', q: 'marí' },
    });
  });

  it("doesn't search a single character, and drops a search cut below it", () => {
    renderFilters({ search: 'ma' });

    type('m');
    act(() => vi.advanceTimersByTime(SEARCH_DEBOUNCE_MS));

    // The previous search ("ma") is removed rather than narrowed to one letter.
    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1' },
    });
  });

  it('clears the box with the other filters, cancelling a pending search', () => {
    renderFilters({ search: 'maría' });

    type('maría g');
    fireEvent.click(screen.getByRole('button', { name: /Quitar filtros/ }));
    act(() => vi.advanceTimersByTime(SEARCH_DEBOUNCE_MS));

    expect(screen.getByLabelText('Persona')).toHaveValue('');
    expect(replace).toHaveBeenCalledTimes(1);
    expect(replace).toHaveBeenCalledWith({
      pathname: '/events',
      query: { contract: 'c1' },
    });
  });
});
