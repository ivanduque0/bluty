import {
  createCmsAuthTestKit,
  type CmsAuthTestKit,
} from '../testing/in-memory-cms-auth.js';
import { LogoutUseCase } from './logout.use-case.js';

describe('LogoutUseCase', () => {
  let kit: CmsAuthTestKit;
  let logout: LogoutUseCase;

  beforeEach(() => {
    kit = createCmsAuthTestKit();
    logout = new LogoutUseCase(kit.refreshTokens, kit.clock);
  });

  it('revokes only the presented refresh token', async () => {
    const user = kit.accounts.seed('staff');
    const { refreshToken } = await kit.sessions.start(user, kit.refreshTokens);
    await kit.sessions.start(user, kit.refreshTokens); // another device

    await logout.execute(refreshToken);

    expect(
      kit.refreshTokens.rows.get(refreshToken.split('.')[0])?.revokedAt,
    ).toEqual(kit.clock.now());
    expect(kit.refreshTokens.activeForUser(user.id)).toHaveLength(1);
  });

  it.each([
    'garbage',
    `3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.${'a'.repeat(43)}`,
  ])('silently ignores invalid token %o', async (token) => {
    await expect(logout.execute(token)).resolves.toBeUndefined();
  });
});
