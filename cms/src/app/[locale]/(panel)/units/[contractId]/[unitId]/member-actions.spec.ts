import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi, endSession } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import {
  addMember,
  changeMember,
  changeRole,
  loadUserDevices,
  lookupPhone,
  releaseUserDevice,
  saveSchedule,
} from './member-actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const { refresh } = await import('next/cache');

const contractId = 'c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b';
const unitId = '9b2c4d6e-8f0a-4b1c-9d3e-5f7a9b1c3d5e';
const membershipId = '1b2c3d4e-5f6a-4b7c-8d9e-0f1a2b3c4d5e';
const ids = { contractId, unitId, membershipId };
const unitFields = { locale: 'es', contractId, unitId };

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('lookupPhone', () => {
  it('returns what the API knows about the phone', async () => {
    const lookup = {
      phone: '+584121234567',
      existingUserName: 'María Gómez',
      alreadyInUnit: false,
    };
    const api = apiAnswering(reply(200, lookup));

    await expect(
      lookupPhone(contractId, unitId, '0412-123-4567', 'es'),
    ).resolves.toEqual({ lookup });
    expect(api.GET).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/units/{unitId}/members/lookup',
      {
        params: {
          path: { contractId, unitId },
          query: { phone: '0412-123-4567' },
        },
      },
    );
  });

  it('rejects an empty phone without calling the API', async () => {
    const api = apiAnswering(reply(200, {}));

    await expect(lookupPhone(contractId, unitId, '  ', 'es')).resolves.toEqual({
      error: 'invalid_phone',
    });
    expect(api.GET).not.toHaveBeenCalled();
  });

  it.each([
    [400, 'invalid_phone'],
    [404, 'not_found'],
    [500, 'unavailable'],
  ])('maps a %i to %s', async (status, error) => {
    apiAnswering(reply(status, { code: 'ANY' }));

    await expect(lookupPhone(contractId, unitId, '123', 'es')).resolves.toEqual(
      { error },
    );
  });
});

describe('addMember', () => {
  it('adds a new person with name and email, then refreshes', async () => {
    const api = apiAnswering(reply(201, { id: membershipId }));

    const state = await addMember(
      {},
      formData({
        ...unitFields,
        phone: '+584121234567',
        role: 'secondary',
        fullName: ' Luis Pérez ',
        email: 'luis@example.com',
      }),
    );

    expect(state).toEqual({ saved: true });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/units/{unitId}/members',
      {
        params: { path: { contractId, unitId } },
        body: {
          phone: '+584121234567',
          role: 'secondary',
          fullName: 'Luis Pérez',
          email: 'luis@example.com',
        },
      },
    );
    expect(refresh).toHaveBeenCalled();
  });

  it('sends neither name nor email for an existing account', async () => {
    const api = apiAnswering(reply(201, { id: membershipId }));

    await addMember(
      {},
      formData({ ...unitFields, phone: '+584121234567', role: 'primary' }),
    );

    expect(api.POST).toHaveBeenCalledWith(expect.any(String), {
      params: expect.anything(),
      body: {
        phone: '+584121234567',
        role: 'primary',
        fullName: undefined,
        email: undefined,
      },
    });
  });

  it('marks invalid fields without calling the API', async () => {
    const api = apiAnswering(reply(201, {}));

    const state = await addMember(
      {},
      formData({
        ...unitFields,
        phone: '+584121234567',
        role: 'owner',
        fullName: 'L',
        email: 'not-an-email',
      }),
    );

    expect(state.invalid).toEqual(
      expect.arrayContaining(['role', 'fullName', 'email']),
    );
    expect(api.POST).not.toHaveBeenCalled();
  });

  it.each([
    ['MEMBER_LIMIT_EXCEEDED', 409, { error: 'limit' }],
    ['MEMBER_ALREADY_IN_UNIT', 409, { error: 'already_in_unit' }],
    ['EMAIL_TAKEN', 409, { error: 'email_taken', invalid: ['email'] }],
    ['FULL_NAME_REQUIRED', 400, { invalid: ['fullName'] }],
    ['INVALID_PHONE', 400, { error: 'invalid_phone' }],
    ['UNIT_NOT_FOUND', 404, { error: 'not_found' }],
  ])('maps %s to the form state', async (code, status, expected) => {
    apiAnswering(reply(status, { code }));

    const state = await addMember(
      {},
      formData({ ...unitFields, phone: '+584121234567', role: 'employee' }),
    );

    expect(state).toEqual(expected);
    expect(refresh).not.toHaveBeenCalled();
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(
      addMember(
        {},
        formData({ ...unitFields, phone: '+584121234567', role: 'employee' }),
      ),
    ).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('es');
  });
});

describe('changeRole', () => {
  it('sends only the new role', async () => {
    const api = apiAnswering(reply(200, { id: membershipId }));

    const state = await changeRole(
      {},
      formData({ ...unitFields, membershipId, role: 'primary' }),
    );

    expect(state).toEqual({ saved: true });
    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}',
      { params: { path: ids }, body: { role: 'primary' } },
    );
  });

  it('reports a full role', async () => {
    apiAnswering(reply(409, { code: 'MEMBER_LIMIT_EXCEEDED' }));

    const state = await changeRole(
      {},
      formData({ ...unitFields, membershipId, role: 'primary' }),
    );

    expect(state).toEqual({ error: 'limit' });
  });
});

describe('changeMember', () => {
  it.each([
    ['suspend', 'POST', '/suspend'],
    ['reactivate', 'POST', '/reactivate'],
    ['remove', 'DELETE', ''],
  ] as const)('%s calls %s …%s', async (change, method, suffix) => {
    const api = apiAnswering(reply(204));

    await expect(changeMember(change, ids, 'es')).resolves.toBeUndefined();
    expect(api[method]).toHaveBeenCalledWith(
      `/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}${suffix}`,
      { params: { path: ids } },
    );
    expect(refresh).toHaveBeenCalled();
  });

  it('treats an already suspended (or reactivated) member as done', async () => {
    apiAnswering(reply(409, { code: 'MEMBERSHIP_ALREADY_SUSPENDED' }));

    await expect(changeMember('suspend', ids, 'es')).resolves.toBeUndefined();
    expect(refresh).toHaveBeenCalled();
  });

  it('reports a member removed meanwhile', async () => {
    apiAnswering(reply(404));

    await expect(changeMember('remove', ids, 'es')).resolves.toBe('not_found');
  });
});

describe('saveSchedule', () => {
  const windows = [
    { dayOfWeek: 'monday' as const, start: '08:00', end: '17:00' },
  ];

  it('replaces the schedule, or clears it with null', async () => {
    const api = apiAnswering(reply(200, { id: membershipId }));

    await expect(saveSchedule(ids, windows, 'es')).resolves.toBeUndefined();
    await saveSchedule(ids, null, 'es');

    const path =
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}';
    expect(api.PATCH).toHaveBeenNthCalledWith(1, path, {
      params: { path: ids },
      body: { schedule: windows },
    });
    expect(api.PATCH).toHaveBeenNthCalledWith(2, path, {
      params: { path: ids },
      body: { schedule: null },
    });
    expect(refresh).toHaveBeenCalled();
  });

  it.each([
    [400, 'invalid'],
    [404, 'not_found'],
    [500, 'unavailable'],
  ])('maps a %i to %s', async (status, error) => {
    apiAnswering(reply(status, { code: 'INVALID_SCHEDULE' }));

    await expect(saveSchedule(ids, windows, 'es')).resolves.toBe(error);
  });
});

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
