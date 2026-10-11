import { describe, expect, it, vi } from 'vitest';
import { isSuperAdmin } from '@/lib/auth/current-user';
import { TechnicalNavGroup } from './app-sidebar';
import { SuperAdminNav } from './super-admin-nav';

vi.mock('@/lib/auth/current-user', () => ({ isSuperAdmin: vi.fn() }));

describe('SuperAdminNav', () => {
  it('shows the technical group (devices) to super admins', async () => {
    vi.mocked(isSuperAdmin).mockResolvedValue(true);

    const element = await SuperAdminNav();

    expect(element?.type).toBe(TechnicalNavGroup);
  });

  it('shows nothing to staff', async () => {
    vi.mocked(isSuperAdmin).mockResolvedValue(false);

    await expect(SuperAdminNav()).resolves.toBeNull();
  });
});
