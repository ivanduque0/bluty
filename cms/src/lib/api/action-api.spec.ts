import { beforeEach, describe, expect, it, vi } from 'vitest';
import { endSession } from './action-api';

vi.mock('server-only', () => ({}));
vi.mock('next/headers', () => ({
  cookies: vi.fn(async () => ({ delete: vi.fn(), set: vi.fn(), get: vi.fn() })),
  headers: vi.fn(),
}));
vi.mock('next/navigation', () => ({ redirect: vi.fn() }));

const { redirect } = await import('next/navigation');

describe('endSession', () => {
  beforeEach(() => vi.mocked(redirect).mockClear());

  it('sends English, the default language, to /login and Spanish to /es/login', async () => {
    await endSession('en');
    await endSession('es');

    expect(vi.mocked(redirect).mock.calls).toEqual([['/login'], ['/es/login']]);
  });
});
