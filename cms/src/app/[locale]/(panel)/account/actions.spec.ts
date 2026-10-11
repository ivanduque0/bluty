import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi } from '@/lib/api/action-api';
import { writeSession } from '@/lib/session/session-cookies';
import { fakeApi, formData, reply } from '@/test/fake-api';
import { changeOwnPassword } from './actions';

const store = { set: vi.fn() };
vi.mock('next/headers', () => ({ cookies: async () => store }));
vi.mock('@/lib/session/session-cookies', () => ({ writeSession: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const fields = {
  locale: 'es',
  currentPassword: 'my-old-password',
  newPassword: 'a-brand-new-password',
  confirmation: 'a-brand-new-password',
};

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('changeOwnPassword', () => {
  it('sends both passwords and keeps the fresh session in the cookies', async () => {
    const tokens = { accessToken: 'a', expiresIn: 900, refreshToken: 'r' };
    const api = apiAnswering(reply(200, tokens));

    await expect(changeOwnPassword({}, formData(fields))).resolves.toEqual({
      saved: true,
    });
    expect(api.POST).toHaveBeenCalledWith('/cms/users/me/password', {
      body: {
        currentPassword: 'my-old-password',
        newPassword: 'a-brand-new-password',
      },
    });
    // Without this, the next request would find every session revoked.
    expect(writeSession).toHaveBeenCalledWith(store, tokens);
  });

  it('checks the new password and its repetition before calling the API', async () => {
    const api = apiAnswering(reply(200, {}));

    await expect(
      changeOwnPassword(
        {},
        formData({ ...fields, confirmation: 'something-else' }),
      ),
    ).resolves.toEqual({ problem: 'mismatch' });
    await expect(
      changeOwnPassword(
        {},
        formData({ ...fields, newPassword: 'short', confirmation: 'short' }),
      ),
    ).resolves.toEqual({ problem: 'length' });
    expect(api.POST).not.toHaveBeenCalled();
  });

  it.each([
    [400, 'WRONG_CURRENT_PASSWORD', { wrongCurrent: true }],
    [400, 'PASSWORD_UNCHANGED', { unchanged: true }],
    [429, undefined, { error: 'too_many_attempts' }],
    [500, undefined, { error: 'unavailable' }],
  ])('maps a %i %s', async (status, code, expected) => {
    apiAnswering(reply(status, code ? { code } : undefined));

    await expect(changeOwnPassword({}, formData(fields))).resolves.toEqual(
      expected,
    );
    expect(writeSession).not.toHaveBeenCalled();
  });
});
