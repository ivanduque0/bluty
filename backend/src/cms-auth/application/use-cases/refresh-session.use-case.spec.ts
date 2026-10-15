import {
  InvalidRefreshTokenError,
  RefreshTokenJustRotatedError,
} from '../../domain/cms-auth-errors.js';
import { REFRESH_REUSE_GRACE_MS } from '../../domain/refresh-token.js';
import type { CmsAccount } from '../ports/cms-account.repository.js';
import {
  createCmsAuthTestKit,
  type CmsAuthTestKit,
} from '../testing/in-memory-cms-auth.js';
import { RefreshSessionUseCase } from './refresh-session.use-case.js';

const DAY_MS = 24 * 60 * 60 * 1000;

describe('RefreshSessionUseCase', () => {
  let kit: CmsAuthTestKit;
  let refresh: RefreshSessionUseCase;
  let user: CmsAccount;

  const startSession = async (): Promise<string> =>
    (await kit.sessions.start(user, kit.refreshTokens)).refreshToken;
  const idOf = (token: string) => token.split('.')[0];

  beforeEach(() => {
    kit = createCmsAuthTestKit();
    refresh = new RefreshSessionUseCase(
      kit.accounts,
      kit.refreshTokens,
      kit.unitOfWork,
      kit.sessions,
      kit.clock,
    );
    user = kit.accounts.seed('super_admin');
  });

  it('rotates: revokes the presented token and links it to its replacement', async () => {
    const first = await startSession();

    const next = await refresh.execute(first);

    expect(next.refreshToken).not.toBe(first);
    expect(next.accessToken).toBe(`access:${user.id}:super_admin`);
    expect(kit.refreshTokens.rows.get(idOf(first))).toMatchObject({
      revokedAt: kit.clock.now(),
      replacedById: idOf(next.refreshToken),
    });
    expect(kit.refreshTokens.activeForUser(user.id)).toHaveLength(1);
  });

  it('treats reuse of a rotated token as theft and revokes every session', async () => {
    const first = await startSession();
    const otherDevice = await startSession();
    const second = await refresh.execute(first);
    kit.clock.advanceBy(REFRESH_REUSE_GRACE_MS);

    await expect(refresh.execute(first)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );

    expect(kit.refreshTokens.activeForUser(user.id)).toHaveLength(0);
    await expect(refresh.execute(second.refreshToken)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
    await expect(refresh.execute(otherDevice)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
  });

  it('takes a token rotated seconds ago for a race between two requests, ending nothing', async () => {
    const first = await startSession();
    const otherDevice = await startSession();
    const winner = await refresh.execute(first);
    kit.clock.advanceBy(REFRESH_REUSE_GRACE_MS - 1);

    await expect(refresh.execute(first)).rejects.toBeInstanceOf(
      RefreshTokenJustRotatedError,
    );

    // The request that won keeps the session, and nothing else was touched.
    await expect(refresh.execute(winner.refreshToken)).resolves.toBeDefined();
    await expect(refresh.execute(otherDevice)).resolves.toBeDefined();
  });

  it('refuses a token ended without replacement, keeping the sessions started since', async () => {
    // E.g. a password change: every session is revoked, then a fresh one starts.
    const oldBrowser = await startSession();
    await kit.refreshTokens.revokeAllForUser(user.id, kit.clock.now());
    const fresh = await startSession();

    await expect(refresh.execute(oldBrowser)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
    await expect(refresh.execute(fresh)).resolves.toBeDefined();
  });

  it('rejects expired tokens without revoking other sessions', async () => {
    const expiring = await startSession();
    kit.clock.advanceBy(31 * DAY_MS);
    const fresh = await startSession();

    await expect(refresh.execute(expiring)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
    await expect(refresh.execute(fresh)).resolves.toBeDefined();
  });

  it('rejects tokens of deleted users', async () => {
    const token = await startSession();
    kit.accounts.markDeleted(user.id);

    await expect(refresh.execute(token)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
  });

  it('rejects a token with the right id but a wrong secret', async () => {
    const token = await startSession();
    const forged = `${idOf(token)}.${'A'.repeat(43)}`;

    await expect(refresh.execute(forged)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
    // A forged secret must not be mistaken for reuse: the real session survives.
    expect(kit.refreshTokens.activeForUser(user.id)).toHaveLength(1);
  });

  it.each([
    '',
    'garbage',
    `3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.${'a'.repeat(43)}`,
  ])('rejects malformed or unknown token %o', async (token) => {
    await expect(refresh.execute(token)).rejects.toBeInstanceOf(
      InvalidRefreshTokenError,
    );
  });

  it('lets only one of two concurrent rotations of the same token win', async () => {
    const token = await startSession();

    const results = await Promise.allSettled([
      refresh.execute(token),
      refresh.execute(token),
    ]);

    expect(results.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    expect(results.filter((r) => r.status === 'rejected')).toHaveLength(1);
  });
});
