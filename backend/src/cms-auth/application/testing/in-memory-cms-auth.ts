import { randomUUID } from 'node:crypto';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import type { CmsRole } from '../../domain/cms-role.js';
import type { RefreshToken } from '../../domain/refresh-token.js';
import {
  AccessTokenIssuer,
  type CmsPrincipal,
  type IssuedAccessToken,
} from '../ports/access-token-issuer.js';
import {
  CmsAccountRepository,
  type CmsAccount,
} from '../ports/cms-account.repository.js';
import { PasswordHasher } from '../ports/password-hasher.js';
import { RefreshTokenUnitOfWork } from '../ports/refresh-token-unit-of-work.js';
import {
  RefreshTokenRepository,
  type NewRefreshToken,
} from '../ports/refresh-token.repository.js';
import { SessionIssuer } from '../session-issuer.js';

/** In-memory adapters for unit-testing cms-auth use cases without a database. */

export const TEST_PASSWORD = 'a-long-test-password';

export class InMemoryCmsAccountRepository extends CmsAccountRepository {
  private readonly rows = new Map<string, CmsAccount & { deleted: boolean }>();

  findActiveByEmail(email: string): Promise<CmsAccount | null> {
    const row = [...this.rows.values()].find(
      (account) => account.email === email && !account.deleted,
    );
    return Promise.resolve(row ?? null);
  }

  findActiveById(id: string): Promise<CmsAccount | null> {
    const row = this.rows.get(id);
    return Promise.resolve(row && !row.deleted ? row : null);
  }

  seed(role: CmsRole, overrides: Partial<CmsAccount> = {}): CmsAccount {
    const account: CmsAccount = {
      id: randomUUID(),
      email: `${role}@bluty.test`,
      fullName: `Test ${role}`,
      role,
      passwordHash: FakePasswordHasher.hashOf(TEST_PASSWORD),
      createdAt: new Date('2026-01-01T00:00:00Z'),
      ...overrides,
    };
    this.rows.set(account.id, { ...account, deleted: false });
    return account;
  }

  markDeleted(id: string): void {
    const row = this.rows.get(id);
    if (row) row.deleted = true;
  }
}

export class InMemoryRefreshTokenRepository extends RefreshTokenRepository {
  constructor(readonly rows = new Map<string, RefreshToken>()) {
    super();
  }

  findById(id: string): Promise<RefreshToken | null> {
    return Promise.resolve(this.rows.get(id) ?? null);
  }

  create(token: NewRefreshToken): Promise<void> {
    this.rows.set(token.id, { ...token, revokedAt: null, replacedById: null });
    return Promise.resolve();
  }

  revokeIfActive(
    id: string,
    at: Date,
    replacedById?: string,
  ): Promise<boolean> {
    const token = this.rows.get(id);
    if (!token || token.revokedAt) return Promise.resolve(false);
    this.rows.set(id, {
      ...token,
      revokedAt: at,
      replacedById: replacedById ?? null,
    });
    return Promise.resolve(true);
  }

  revokeAllForUser(cmsUserId: string, at: Date): Promise<void> {
    for (const token of this.rows.values()) {
      if (token.cmsUserId === cmsUserId && !token.revokedAt) {
        this.rows.set(token.id, { ...token, revokedAt: at });
      }
    }
    return Promise.resolve();
  }

  activeForUser(cmsUserId: string): RefreshToken[] {
    return [...this.rows.values()].filter(
      (token) => token.cmsUserId === cmsUserId && !token.revokedAt,
    );
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryRefreshTokenUnitOfWork extends RefreshTokenUnitOfWork {
  constructor(private readonly refreshTokens: InMemoryRefreshTokenRepository) {
    super();
  }

  async run<T>(
    work: (refreshTokens: RefreshTokenRepository) => Promise<T>,
  ): Promise<T> {
    const snapshot = new Map(this.refreshTokens.rows);
    try {
      return await work(this.refreshTokens);
    } catch (error) {
      this.refreshTokens.rows.clear();
      for (const [id, token] of snapshot)
        this.refreshTokens.rows.set(id, token);
      throw error;
    }
  }
}

/** Deterministic, fast "hash" so tests don't pay Argon2's cost. */
export class FakePasswordHasher extends PasswordHasher {
  static hashOf(password: string): string {
    return `hashed:${password}`;
  }

  hash(password: string): Promise<string> {
    return Promise.resolve(FakePasswordHasher.hashOf(password));
  }

  verify(hash: string | undefined, password: string): Promise<boolean> {
    return Promise.resolve(hash === FakePasswordHasher.hashOf(password));
  }
}

export class FakeAccessTokenIssuer extends AccessTokenIssuer {
  issue(principal: CmsPrincipal): Promise<IssuedAccessToken> {
    return Promise.resolve({
      token: `access:${principal.id}:${principal.role}`,
      expiresIn: 900,
    });
  }

  verify(token: string): Promise<CmsPrincipal | null> {
    const [prefix, id, role] = token.split(':');
    return Promise.resolve(
      prefix === 'access' ? { id, role: role as CmsRole } : null,
    );
  }
}

/** Everything a cms-auth use case needs, wired with in-memory adapters. */
export function createCmsAuthTestKit(refreshTokenTtlDays = 30) {
  const clock = new FixedClock();
  const accounts = new InMemoryCmsAccountRepository();
  const refreshTokens = new InMemoryRefreshTokenRepository();
  const passwords = new FakePasswordHasher();
  const accessTokens = new FakeAccessTokenIssuer();
  const unitOfWork = new InMemoryRefreshTokenUnitOfWork(refreshTokens);
  const sessions = new SessionIssuer(accessTokens, clock, {
    refreshTokenTtlDays,
  });

  return {
    clock,
    accounts,
    refreshTokens,
    passwords,
    accessTokens,
    unitOfWork,
    sessions,
  };
}

export type CmsAuthTestKit = ReturnType<typeof createCmsAuthTestKit>;
