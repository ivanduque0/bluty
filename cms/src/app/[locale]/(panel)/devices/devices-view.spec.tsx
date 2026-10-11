import { screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { serverApi } from '@/lib/api/server-api';
import { isSuperAdmin } from '@/lib/auth/current-user';
import { fakeApi, reply } from '@/test/fake-api';
import { renderWithIntl } from '@/test/render';
import { DevicesView } from './devices-view';

vi.mock('@/lib/auth/current-user', () => ({ isSuperAdmin: vi.fn() }));
vi.mock('@/lib/api/server-api', async (original) => ({
  ...(await original<typeof import('@/lib/api/server-api')>()),
  serverApi: vi.fn(),
}));
vi.mock('next-intl/server', async () => {
  const messages = (await import('../../../../../messages/es.json')).default;
  const { createTranslator } = await import('next-intl');
  return {
    getTranslations: async (namespace: string) =>
      createTranslator({
        locale: 'es',
        messages,
        namespace: namespace as never,
      }),
  };
});

describe('DevicesView', () => {
  it('tells staff the section is for super admins, without asking the API for devices', async () => {
    const api = fakeApi(reply(200, []));
    vi.mocked(serverApi).mockResolvedValue(api);
    vi.mocked(isSuperAdmin).mockResolvedValue(false);

    renderWithIntl(await DevicesView({}));

    expect(
      screen.getByText('Solo para superadministradores'),
    ).toBeInTheDocument();
    expect(api.GET).not.toHaveBeenCalled();
  });
});
