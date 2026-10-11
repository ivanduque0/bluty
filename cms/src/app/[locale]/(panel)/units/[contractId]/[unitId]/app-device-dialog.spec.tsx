import { act, fireEvent, screen, waitFor } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { AppDeviceDialog } from './app-device-dialog';
import { loadUserDevices, releaseUserDevice } from './member-actions';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./member-actions', () => ({
  loadUserDevices: vi.fn(),
  releaseUserDevice: vi.fn(),
}));

const current = {
  id: 'd2',
  name: 'iPhone de María',
  platform: 'ios' as const,
  boundAt: '2026-09-01T00:00:00Z',
  lastSyncAt: null,
  releasedAt: null,
  releasedById: null,
};
const old = {
  ...current,
  id: 'd1',
  name: null,
  platform: 'android' as const,
  releasedAt: '2026-08-31T00:00:00Z',
};

describe('AppDeviceDialog', () => {
  it('shows the current phone and the previous ones, and releases the current', async () => {
    vi.mocked(releaseUserDevice).mockResolvedValue(undefined);
    vi.mocked(loadUserDevices).mockResolvedValue({
      devices: [{ ...current, releasedAt: '2026-10-11T00:00:00Z' }, old],
    });
    await act(async () => {
      renderWithIntl(
        <AppDeviceDialog
          userId="user-1"
          name="María Gómez"
          data={Promise.resolve({ devices: [current, old] })}
          onOpenChange={vi.fn()}
        />,
      );
    });

    expect(screen.getByText('iPhone de María')).toBeInTheDocument();
    expect(screen.getByText('Actual')).toBeInTheDocument();
    expect(screen.getByText('Anteriores')).toBeInTheDocument();
    fireEvent.click(
      screen.getByRole('button', { name: 'Liberar este teléfono' }),
    );
    fireEvent.click(screen.getByRole('button', { name: 'Liberar teléfono' }));

    await waitFor(() =>
      expect(releaseUserDevice).toHaveBeenCalledWith('user-1', 'es'),
    );
    // Reloaded: no current phone any more.
    expect(
      await screen.findByText(/No tiene ningún teléfono vinculado/),
    ).toBeInTheDocument();
  });
});
