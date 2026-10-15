import { afterEach, describe, expect, it, vi } from 'vitest';
import { refreshSession } from './refresh-session';

vi.mock('@/lib/api/config', () => ({ apiUrl: () => 'http://api.test' }));

const answer = (status: number, body: unknown) =>
  vi.stubGlobal(
    'fetch',
    vi.fn(async () => Response.json(body, { status })),
  );

describe('refreshSession', () => {
  afterEach(() => vi.unstubAllGlobals());

  it('returns the new tokens', async () => {
    const tokens = { accessToken: 'a', refreshToken: 'r', expiresIn: 900 };
    answer(200, tokens);

    expect(await refreshSession('old', null)).toEqual({
      status: 'renewed',
      tokens,
    });
  });

  it('tells a race with another request apart from an ended session', async () => {
    answer(401, { code: 'REFRESH_TOKEN_JUST_ROTATED' });
    expect(await refreshSession('old', null)).toEqual({ status: 'raced' });

    answer(401, { code: 'INVALID_REFRESH_TOKEN' });
    expect(await refreshSession('old', null)).toEqual({ status: 'ended' });
  });

  it('ends the session when the API is unreachable', async () => {
    vi.stubGlobal(
      'fetch',
      vi.fn(async () => {
        throw new TypeError('fetch failed');
      }),
    );

    expect(await refreshSession('old', null)).toEqual({ status: 'ended' });
  });
});
