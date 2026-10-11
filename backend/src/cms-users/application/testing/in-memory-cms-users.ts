import { randomUUID } from 'node:crypto';
import {
  createCmsAuthTestKit,
  FakePasswordHasher,
  InMemoryRefreshTokenRepository,
  TEST_PASSWORD,
} from '../../../cms-auth/application/testing/in-memory-cms-auth.js';
import type { CmsRole } from '../../../cms-auth/domain/cms-role.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import { CmsEmailTakenError } from '../../domain/cms-user-errors.js';
import type { CmsUser } from '../../domain/cms-user.js';
import {
  CmsUserRepository,
  type NewCmsUser,
} from '../ports/cms-user.repository.js';
import {
  CmsUsersUnitOfWork,
  type CmsUsersTransaction,
} from '../ports/cms-users-unit-of-work.js';

/** In-memory adapters for unit-testing cms-users use cases without a database. */

export class InMemoryCmsUserRepository extends CmsUserRepository {
  constructor(
    readonly rows = new Map<string, CmsUser>(),
    private readonly clock = new FixedClock(),
  ) {
    super();
  }

  findActiveById(id: string): Promise<CmsUser | null> {
    const user = this.rows.get(id);
    return Promise.resolve(user && !user.deletedAt ? user : null);
  }

  existsByEmail(email: string): Promise<boolean> {
    return Promise.resolve(
      [...this.rows.values()].some((row) => row.email === email),
    );
  }

  listActive(): Promise<CmsUser[]> {
    return Promise.resolve(
      [...this.rows.values()].filter((row) => !row.deletedAt),
    );
  }

  async create(user: NewCmsUser): Promise<CmsUser> {
    if (await this.existsByEmail(user.email)) throw new CmsEmailTakenError();
    const created: CmsUser = {
      ...user,
      id: randomUUID(),
      createdAt: this.clock.now(),
      deletedAt: null,
    };
    this.rows.set(created.id, created);
    return created;
  }

  softDelete(id: string, at: Date): Promise<void> {
    const user = this.rows.get(id);
    if (user) this.rows.set(id, { ...user, deletedAt: at });
    return Promise.resolve();
  }

  updatePasswordHash(id: string, passwordHash: string): Promise<void> {
    const user = this.rows.get(id);
    if (user) this.rows.set(id, { ...user, passwordHash });
    return Promise.resolve();
  }

  seed(role: CmsRole, overrides: Partial<CmsUser> = {}): CmsUser {
    const user: CmsUser = {
      id: randomUUID(),
      email: `${role}@bluty.test`,
      fullName: `Test ${role}`,
      role,
      passwordHash: FakePasswordHasher.hashOf(TEST_PASSWORD),
      createdAt: this.clock.now(),
      deletedAt: null,
      ...overrides,
    };
    this.rows.set(user.id, user);
    return user;
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryCmsUsersUnitOfWork extends CmsUsersUnitOfWork {
  constructor(
    private readonly users: InMemoryCmsUserRepository,
    private readonly sessions: InMemoryRefreshTokenRepository,
    private readonly audit: InMemoryAuditTrail,
  ) {
    super();
  }

  async run<T>(work: (tx: CmsUsersTransaction) => Promise<T>): Promise<T> {
    const snapshot = {
      users: new Map(this.users.rows),
      sessions: new Map(this.sessions.rows),
      audit: [...this.audit.entries],
    };
    try {
      return await work({
        users: this.users,
        sessions: this.sessions,
        audit: this.audit,
      });
    } catch (error) {
      restore(this.users.rows, snapshot.users);
      restore(this.sessions.rows, snapshot.sessions);
      this.audit.entries.splice(0, Infinity, ...snapshot.audit);
      throw error;
    }
  }
}

function restore<K, V>(target: Map<K, V>, source: Map<K, V>): void {
  target.clear();
  for (const [key, value] of source) target.set(key, value);
}

/** Everything a cms-users use case needs, wired with in-memory adapters. */
export function createCmsUsersTestKit() {
  const auth = createCmsAuthTestKit();
  const users = new InMemoryCmsUserRepository(new Map(), auth.clock);
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryCmsUsersUnitOfWork(
    users,
    auth.refreshTokens,
    audit,
  );

  return {
    clock: auth.clock,
    users,
    audit,
    unitOfWork,
    passwords: auth.passwords,
    /** Sessions live in cms-auth; used here to check that deleting a user revokes them. */
    refreshTokens: auth.refreshTokens,
    sessions: auth.sessions,
  };
}

export type CmsUsersTestKit = ReturnType<typeof createCmsUsersTestKit>;
