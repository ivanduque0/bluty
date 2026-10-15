import { NextRequest } from 'next/server';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { proxy } from './proxy';
import { refreshSession } from './lib/session/refresh-session';

vi.mock('./lib/session/refresh-session', () => ({ refreshSession: vi.fn() }));
vi.mock('next-intl/middleware', () => ({
  default: () => () => new Response(null, { status: 200 }),
}));

const expiredAccess = (
  cookie = 'bluty_refresh=old-token',
  path = '/es/contracts?tab=1',
) => new NextRequest(`http://cms.test${path}`, { headers: { cookie } });

describe('proxy session renewal', () => {
  beforeEach(() => vi.mocked(refreshSession).mockReset());

  it('renews an expired access token and reloads the same page with the new cookies', async () => {
    vi.mocked(refreshSession).mockResolvedValue({
      status: 'renewed',
      tokens: { accessToken: 'a', refreshToken: 'r', expiresIn: 900 },
    });

    const response = await proxy(expiredAccess());

    expect(response.headers.get('location')).toBe(
      'http://cms.test/es/contracts?tab=1',
    );
    expect(response.cookies.get('bluty_access')?.value).toBe('a');
  });

  it('when another request renewed first, reloads the page keeping the cookies it set', async () => {
    vi.mocked(refreshSession).mockResolvedValue({ status: 'raced' });

    const response = await proxy(expiredAccess());

    expect(response.headers.get('location')).toBe(
      'http://cms.test/es/contracts?tab=1',
    );
    // Clearing them here would log the browser out of the session the winner renewed.
    expect(response.cookies.get('bluty_access')).toBeUndefined();
    expect(response.cookies.get('bluty_refresh')).toBeUndefined();
  });

  it('gives up after two races, so the browser never loops', async () => {
    vi.mocked(refreshSession).mockResolvedValue({ status: 'raced' });

    const first = await proxy(expiredAccess());
    const retries = first.cookies.get('bluty_renew_retries')?.value;
    const second = await proxy(
      expiredAccess(`bluty_refresh=old-token; bluty_renew_retries=${retries}`),
    );
    const third = await proxy(
      expiredAccess(
        `bluty_refresh=old-token; bluty_renew_retries=${second.cookies.get('bluty_renew_retries')?.value}`,
      ),
    );

    expect(second.headers.get('location')).toBe(
      'http://cms.test/es/contracts?tab=1',
    );
    expect(third.headers.get('location')).toMatch(/\/es\/login/);
  });

  it('reloads a path starting with two slashes on this site, never on another', async () => {
    vi.mocked(refreshSession).mockResolvedValue({ status: 'raced' });

    const response = await proxy(
      expiredAccess('bluty_refresh=old-token', '//evil.example/x'),
    );

    expect(new URL(response.headers.get('location')!).host).toBe('cms.test');
  });

  it('sends the browser to the login page when the session ended', async () => {
    vi.mocked(refreshSession).mockResolvedValue({ status: 'ended' });

    const response = await proxy(expiredAccess());

    expect(response.headers.get('location')).toMatch(
      /^http:\/\/cms\.test\/es\/login\?next=/,
    );
    expect(response.cookies.get('bluty_refresh')?.value).toBe('');
  });
});
