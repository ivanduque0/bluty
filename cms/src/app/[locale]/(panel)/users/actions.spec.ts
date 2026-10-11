import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import { createCmsUser, deleteCmsUser, setCmsUserPassword } from './actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const valid = {
  locale: 'es',
  fullName: ' Luis Pérez ',
  email: ' Luis@Bluty.DEV ',
  role: 'staff',
  password: 'a-long-initial-password',
};

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('createCmsUser', () => {
  it('creates the account with a trimmed name and a lower-case email', async () => {
    const api = apiAnswering(reply(201, { id: 'u1' }));

    await expect(createCmsUser({}, formData(valid))).resolves.toEqual({
      saved: true,
    });
    expect(api.POST).toHaveBeenCalledWith('/cms/users', {
      body: {
        fullName: 'Luis Pérez',
        email: 'luis@bluty.dev',
        role: 'staff',
        password: 'a-long-initial-password',
      },
    });
  });

  it('rejects a short password, a bad email and an unknown role', async () => {
    const api = apiAnswering(reply(201, {}));

    const state = await createCmsUser(
      {},
      formData({ ...valid, email: 'luis', role: 'owner', password: 'short' }),
    );

    expect(state.invalid).toEqual(
      expect.arrayContaining(['email', 'role', 'password']),
    );
    expect(api.POST).not.toHaveBeenCalled();
  });

  it.each([
    [409, { emailTaken: true }],
    [403, { error: 'forbidden' }],
    [500, { error: 'unavailable' }],
  ])('maps a %i', async (status, expected) => {
    apiAnswering(reply(status, { code: 'ANY' }));

    await expect(createCmsUser({}, formData(valid))).resolves.toEqual(expected);
  });
});

describe('deleteCmsUser', () => {
  it.each([
    [204, undefined, undefined],
    [400, 'CANNOT_DELETE_SELF', 'self'],
    [403, undefined, 'forbidden'],
    [404, 'CMS_USER_NOT_FOUND', 'not_found'],
  ])('maps a %i (%s) to %s', async (status, code, expected) => {
    apiAnswering(reply(status, code ? { code } : undefined));

    await expect(deleteCmsUser('u1', 'es')).resolves.toBe(expected);
  });
});

describe('setCmsUserPassword', () => {
  const fields = {
    locale: 'es',
    id: 'u2',
    newPassword: 'set-by-the-admin-123',
    confirmation: 'set-by-the-admin-123',
  };

  it('sends only the new password', async () => {
    const api = apiAnswering(reply(204));

    await expect(setCmsUserPassword({}, formData(fields))).resolves.toEqual({
      saved: true,
    });
    expect(api.PUT).toHaveBeenCalledWith('/cms/users/{id}/password', {
      params: { path: { id: 'u2' } },
      body: { newPassword: 'set-by-the-admin-123' },
    });
  });

  it('refuses a repetition that differs, without calling the API', async () => {
    const api = apiAnswering(reply(204));

    await expect(
      setCmsUserPassword({}, formData({ ...fields, confirmation: 'typo' })),
    ).resolves.toEqual({ problem: 'mismatch' });
    expect(api.PUT).not.toHaveBeenCalled();
  });

  it.each([
    [403, { error: 'forbidden' }],
    [404, { error: 'not_found' }],
  ])('maps a %i', async (status, expected) => {
    apiAnswering(reply(status));

    await expect(setCmsUserPassword({}, formData(fields))).resolves.toEqual(
      expected,
    );
  });
});
