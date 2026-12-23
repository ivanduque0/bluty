import { cookies } from 'next/headers';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { formData } from '@/test/fake-api';
import { login } from './auth-actions';

vi.mock('next/headers', () => ({
  cookies: vi.fn(),
  headers: vi.fn(async () => new Headers()),
}));
vi.mock('next/navigation', () => ({
  redirect: vi.fn((path: string) => {
    throw new Error(`NEXT_REDIRECT ${path}`);
  }),
}));

const tokens = { accessToken: 'a1', refreshToken: 'r1', expiresIn: 900 };
const store = { set: vi.fn(), get: vi.fn(), delete: vi.fn() };

/** The API, answering login with a session and /me with `me`. */
function apiWith(me: () => Response) {
  const api = vi.fn(async (url: string, init?: RequestInit) => {
    if (url.endsWith('/cms/auth/login')) return Response.json(tokens);
    if (url.endsWith('/cms/auth/me')) return me();
    return new Response(null, { status: init ? 204 : 404 });
  });
  vi.stubGlobal('fetch', api);
  return api;
}

const submit = () =>
  login({}, formData({ email: 'a@b.co', password: 'secret', locale: 'es' }));

const revoked = (api: ReturnType<typeof apiWith>) =>
  api.mock.calls.filter(
    ([url, init]) =>
      url.endsWith('/cms/auth/logout') &&
      init?.body === JSON.stringify({ refreshToken: 'r1' }),
  ).length;

beforeEach(() => {
  vi.clearAllMocks();
  vi.stubEnv('API_URL', 'http://api.test');
  vi.mocked(cookies).mockResolvedValue(store as never);
});
afterEach(() => {
  vi.unstubAllGlobals();
  vi.unstubAllEnvs();
});

describe('login', () => {
  it.each(['super_admin', 'staff'])('lets a %s in', async (role) => {
    const api = apiWith(() => Response.json({ role }));

    await expect(submit()).rejects.toThrow('NEXT_REDIRECT /');
    expect(store.set).toHaveBeenCalled();
    expect(revoked(api)).toBe(0);
  });

  it('refuses a technician: no cookies, and the session ends', async () => {
    const api = apiWith(() => Response.json({ role: 'technician' }));

    await expect(submit()).resolves.toEqual({ error: 'no_access' });
    expect(store.set).not.toHaveBeenCalled();
    expect(revoked(api)).toBe(1);
  });

  it('lets nobody in when the role is unknown', async () => {
    const api = apiWith(() => new Response(null, { status: 503 }));

    await expect(submit()).resolves.toEqual({ error: 'unavailable' });
    expect(store.set).not.toHaveBeenCalled();
    expect(revoked(api)).toBe(1);
  });
});
