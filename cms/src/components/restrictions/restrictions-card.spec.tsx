import { fireEvent, screen, waitFor } from '@testing-library/react';
import { toast } from 'sonner';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { setRestriction } from '@/lib/restrictions/actions';
import type { RestrictionRow } from '@/lib/restrictions/rows';
import { renderWithIntl } from '@/test/render';
import { RestrictionsCard } from './restrictions-card';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('@/lib/restrictions/actions', () => ({ setRestriction: vi.fn() }));

const level = { scope: 'unit', contractId: 'c1', unitId: 'u1' } as const;

function row(
  overrides: Partial<RestrictionRow> & Pick<RestrictionRow, 'key' | 'target'>,
): RestrictionRow {
  return {
    restrictedHere: false,
    setByMember: false,
    blockedAbove: null,
    ...overrides,
  };
}

const rows: RestrictionRow[] = [
  row({
    key: 'service:remote_open',
    target: { kind: 'service', service: 'remote_open' },
  }),
  // Blocked by the contract: the unit can't allow it.
  row({
    key: 'service:ble_open',
    target: { kind: 'service', service: 'ble_open' },
    blockedAbove: 'contract',
  }),
  row({
    key: 'gate:g1',
    target: { kind: 'gate', gateId: 'g1' },
    name: 'Main gate',
    restrictedHere: true,
    setByMember: true,
  }),
];

const toggle = (name: RegExp) => screen.getByRole('switch', { name });

beforeEach(() => vi.clearAllMocks());

describe('RestrictionsCard', () => {
  it('shows each row as allowed, blocked here, or locked by a higher level', () => {
    renderWithIntl(<RestrictionsCard level={level} rows={rows} />);

    expect(toggle(/Apertura remota/)).toBeChecked();
    expect(toggle(/Bluetooth/)).not.toBeChecked();
    expect(toggle(/Bluetooth/)).toBeDisabled();
    expect(screen.getByText('Bloqueado en el contrato')).toBeInTheDocument();
    expect(toggle(/Main gate/)).not.toBeChecked();
    expect(toggle(/Main gate/)).toBeEnabled();
    expect(
      screen.getByText('Bloqueado por un miembro principal'),
    ).toBeInTheDocument();
  });

  it('blocks a service at its level when switched off', async () => {
    vi.mocked(setRestriction).mockResolvedValue(undefined);
    renderWithIntl(<RestrictionsCard level={level} rows={rows} />);

    fireEvent.click(toggle(/Apertura remota/));

    await waitFor(() =>
      expect(setRestriction).toHaveBeenCalledWith(
        level,
        { kind: 'service', service: 'remote_open' },
        true,
        'es',
      ),
    );
  });

  it('lifts a restriction, even one a primary member set', async () => {
    vi.mocked(setRestriction).mockResolvedValue(undefined);
    const onChanged = vi.fn(async () => {});
    renderWithIntl(
      <RestrictionsCard level={level} rows={rows} onChanged={onChanged} />,
    );

    fireEvent.click(toggle(/Main gate/));

    await waitFor(() => expect(onChanged).toHaveBeenCalled());
    expect(setRestriction).toHaveBeenCalledWith(
      level,
      { kind: 'gate', gateId: 'g1' },
      false,
      'es',
    );
  });

  it('lets a level lift its own restriction even when a higher level also blocks it', () => {
    renderWithIntl(
      <RestrictionsCard
        level={level}
        rows={[
          row({
            key: 'gate:g2',
            target: { kind: 'gate', gateId: 'g2' },
            name: 'Pool',
            restrictedHere: true,
            blockedAbove: 'contract',
          }),
        ]}
      />,
    );

    expect(toggle(/Pool/)).toBeEnabled();
    expect(screen.getByText('Bloqueado en el contrato')).toBeInTheDocument();
  });

  it('goes back to the saved state and says so when the change fails', async () => {
    vi.mocked(setRestriction).mockResolvedValue('unavailable');
    renderWithIntl(<RestrictionsCard level={level} rows={rows} />);

    fireEvent.click(toggle(/Apertura remota/));

    await waitFor(() =>
      expect(toast.error).toHaveBeenCalledWith(
        'No se pudo guardar el cambio. Intenta de nuevo.',
      ),
    );
    await waitFor(() => expect(toggle(/Apertura remota/)).toBeChecked());
  });
});
