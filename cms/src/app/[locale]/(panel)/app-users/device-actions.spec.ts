import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi } from '@/lib/api/action-api';
import { fakeApi, reply } from '@/test/fake-api';
import { loadUserDevices, releaseUserDevice } from './device-actions';

vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('app user devices', () => {
  it('lists the phones of the member’s app account', async () => {
    const api = apiAnswering(reply(200, [{ id: 'd1' }]));

    await expect(loadUserDevices('user-1', 'es')).resolves.toEqual({
      devices: [{ id: 'd1' }],
    });
    expect(api.GET).toHaveBeenCalledWith('/cms/app-users/{userId}/devices', {
      params: { path: { userId: 'user-1' } },
    });
  });

  it('releases the current phone, also when someone already did', async () => {
    const api = apiAnswering(reply(204));
    await expect(releaseUserDevice('user-1', 'es')).resolves.toBeUndefined();
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/app-users/{userId}/devices/release',
      { params: { path: { userId: 'user-1' } } },
    );

    apiAnswering(reply(404, { code: 'NO_ACTIVE_DEVICE' }));
    await expect(releaseUserDevice('user-1', 'es')).resolves.toBeUndefined();
  });

  it('reports an app account that no longer exists', async () => {
    apiAnswering(reply(404, { code: 'APP_USER_NOT_FOUND' }));

    await expect(releaseUserDevice('user-1', 'es')).resolves.toBe('not_found');
  });
});
