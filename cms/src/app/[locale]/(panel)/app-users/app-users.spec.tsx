import { act, fireEvent, screen, waitFor } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { SEARCH_DEBOUNCE_MS } from '@/hooks/use-debounced-search';
import { NextIntlClientProvider } from 'next-intl';
import messages from '../../../../../messages/es.json';
import { renderWithIntl } from '@/test/render';
import { loadMoreAppUsers, type AppUserPage } from './actions';
import { AppUsersList } from './app-users-list';
import { hasFilters, parseFilters, parseSearch, toQuery } from './search';

const replace = vi.fn();
vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({ loadMoreAppUsers: vi.fn() }));
vi.mock('./device-actions', () => ({ loadUserDevices: vi.fn() }));
vi.mock('@/i18n/navigation', () => ({
  useRouter: () => ({ replace }),
  Link: ({ href, ...props }: { href: string }) => <a href={href} {...props} />,
}));

type Row = AppUserPage['items'][number];

// María is in two units: two rows, one per membership.
const maria4b: Row = {
  membershipId: 'm1',
  role: 'primary',
  suspended: false,
  unitId: 'unit-4b',
  unitLabel: 'Apto 4B',
  contractId: 'c1',
  contractName: 'Torres del Parque',
  userId: 'u1',
  fullName: 'María Gómez',
  phone: '+584121234567',
  email: 'maria@example.com',
};
const maria5a: Row = {
  ...maria4b,
  membershipId: 'm2',
  role: 'employee',
  suspended: true,
  unitId: 'unit-5a',
  unitLabel: 'Apto 5A',
};
const ana: Row = {
  ...maria4b,
  membershipId: 'm3',
  userId: 'u2',
  fullName: 'Ana Ruiz',
  email: null,
  contractId: 'c2',
  contractName: 'Residencias El Sol',
  unitId: 'casa-1',
  unitLabel: 'Casa 1',
};
const contracts = [
  { id: 'c1', name: 'Torres del Parque' },
  { id: 'c2', name: 'Residencias El Sol' },
];

beforeEach(() => vi.clearAllMocks());

describe('AppUsersList', () => {
  it('shows one row per membership, each with its contract and unit', () => {
    renderWithIntl(
      <AppUsersList
        filters={{ search: 'ma' }}
        contracts={contracts}
        firstPage={{ items: [maria4b, maria5a, ana], nextCursor: null }}
      />,
    );

    expect(screen.getAllByText('María Gómez')).toHaveLength(2);
    expect(screen.getByRole('link', { name: 'Apto 4B' })).toHaveAttribute(
      'href',
      '/units/c1/unit-4b',
    );
    expect(screen.getByRole('link', { name: 'Apto 5A' })).toHaveAttribute(
      'href',
      '/units/c1/unit-5a',
    );
    expect(screen.getByText('Residencias El Sol')).toBeInTheDocument();
    expect(screen.getByText('Suspendido')).toBeInTheDocument();
    expect(screen.getByText('3 resultados')).toBeInTheDocument();
  });

  it('loads the next page with the same search and appends it', async () => {
    vi.mocked(loadMoreAppUsers).mockResolvedValue({
      page: { items: [ana], nextCursor: null },
    });
    renderWithIntl(
      <AppUsersList
        filters={{ search: 'ma', contractId: 'c1' }}
        contracts={contracts}
        firstPage={{ items: [maria4b], nextCursor: 'next-1' }}
      />,
    );

    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Cargar más' }));
    });

    await waitFor(() =>
      expect(screen.getByText('Ana Ruiz')).toBeInTheDocument(),
    );
    expect(loadMoreAppUsers).toHaveBeenCalledWith(
      { search: 'ma', contractId: 'c1' },
      'next-1',
      'es',
    );
    expect(screen.queryByRole('button', { name: 'Cargar más' })).toBeNull();
  });

  it('keeps the search box, its focus and its text when the results change', () => {
    const view = renderWithIntl(
      <AppUsersList
        filters={{}}
        contracts={contracts}
        firstPage={{ items: [], nextCursor: null }}
      />,
    );
    const box = screen.getByLabelText('Buscar por nombre o teléfono…');
    box.focus();
    fireEvent.change(box, { target: { value: 'mar' } });

    // The server answers the search with new results.
    view.rerender(
      <NextIntlClientProvider
        locale="es"
        messages={messages}
        timeZone="America/Caracas"
      >
        <AppUsersList
          filters={{ search: 'mar' }}
          contracts={contracts}
          firstPage={{ items: [maria4b], nextCursor: null }}
        />
      </NextIntlClientProvider>,
    );

    const after = screen.getByLabelText('Buscar por nombre o teléfono…');
    expect(after).toBe(box);
    expect(after).toHaveFocus();
    expect(after).toHaveValue('mar');
    expect(screen.getByText('María Gómez')).toBeInTheDocument();
  });

  it('starts empty, asking for a search or a contract', () => {
    renderWithIntl(
      <AppUsersList
        filters={{}}
        contracts={contracts}
        firstPage={{ items: [], nextCursor: null }}
      />,
    );

    expect(
      screen.getByText('Busca a alguien o elige un contrato'),
    ).toBeInTheDocument();
    expect(screen.queryByRole('table')).toBeNull();
  });

  it('says who it found nobody for', () => {
    renderWithIntl(
      <AppUsersList
        filters={{ search: 'zz' }}
        contracts={contracts}
        firstPage={{ items: [], nextCursor: null }}
      />,
    );

    expect(screen.getByText('Nadie coincide con «zz».')).toBeInTheDocument();
  });

  describe('search', () => {
    beforeEach(() => vi.useFakeTimers());
    afterEach(() => vi.useRealTimers());

    it('keeps the chosen contract when searching', () => {
      renderWithIntl(
        <AppUsersList
          filters={{ contractId: 'c2' }}
          contracts={contracts}
          firstPage={{ items: [], nextCursor: null }}
        />,
      );

      fireEvent.change(screen.getByLabelText('Buscar por nombre o teléfono…'), {
        target: { value: 'luis' },
      });
      act(() => vi.advanceTimersByTime(SEARCH_DEBOUNCE_MS));

      expect(replace).toHaveBeenCalledWith({
        pathname: '/app-users',
        query: { q: 'luis', contract: 'c2' },
      });
    });

    it('searches once typing stops, through the URL', () => {
      renderWithIntl(
        <AppUsersList
          filters={{}}
          contracts={contracts}
          firstPage={{ items: [maria4b], nextCursor: null }}
        />,
      );
      const box = screen.getByLabelText('Buscar por nombre o teléfono…');

      fireEvent.change(box, { target: { value: '0412' } });
      fireEvent.change(box, { target: { value: '0412-98' } });
      act(() => vi.advanceTimersByTime(SEARCH_DEBOUNCE_MS));

      expect(replace).toHaveBeenCalledTimes(1);
      expect(replace).toHaveBeenCalledWith({
        pathname: '/app-users',
        query: { q: '0412-98' },
      });
    });
  });
});

describe('parseSearch', () => {
  it('knows when nothing narrows the list', () => {
    expect(hasFilters({})).toBe(false);
    expect(hasFilters({ contractId: 'c1' })).toBe(true);
  });

  it('takes 2 to 60 characters, trimmed', () => {
    expect(parseSearch('  ma ')).toBe('ma');
    expect(parseSearch('m')).toBeUndefined();
    expect(parseSearch('x'.repeat(61))).toBeUndefined();
    expect(parseSearch(['a', 'b'])).toBeUndefined();
  });
});

describe('parseFilters / toQuery', () => {
  const id = '5e7a9c1d-3f2b-4a6c-8d0e-2f4a6c8e0b1d';

  it('reads the search and the contract from the URL, dropping bad values', () => {
    expect(parseFilters({ q: 'maría', contract: id })).toEqual({
      search: 'maría',
      contractId: id,
    });
    expect(parseFilters({ q: 'm', contract: 'nope' })).toEqual({
      search: undefined,
      contractId: undefined,
    });
  });

  it('writes back only what is set', () => {
    expect(toQuery({ contractId: id })).toEqual({ contract: id });
    expect(toQuery({})).toEqual({});
  });
});
