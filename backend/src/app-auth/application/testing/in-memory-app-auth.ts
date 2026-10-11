import { randomUUID } from 'node:crypto';
import type { AppUser } from '../../../memberships/domain/membership.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import type { AppRefreshToken } from '../../domain/app-refresh-token.js';
import type { UserDevice } from '../../domain/user-device.js';
import { AppSessionIssuer } from '../app-session-issuer.js';
import {
  AppAccessTokenIssuer,
  type AppPrincipal,
  type IssuedAppAccessToken,
} from '../ports/app-access-token-issuer.js';
import {
  AppAccountRepository,
  type AppMembershipView,
} from '../ports/app-account.repository.js';
import {
  AppAuthUnitOfWork,
  AppUserLock,
  type AppAuthTransaction,
} from '../ports/app-auth-unit-of-work.js';
import {
  AppRefreshTokenRepository,
  type NewAppRefreshToken,
} from '../ports/app-refresh-token.repository.js';
import {
  UserDeviceRepository,
  type NewUserDevice,
} from '../ports/user-device.repository.js';

/** In-memory adapters for unit-testing app-auth use cases without a database. */

export class InMemoryAppAccountRepository extends AppAccountRepository {
  readonly users = new Map<string, AppUser>();
  readonly memberships = new Map<string, AppMembershipView[]>();

  findByPhone(phone: string): Promise<AppUser | null> {
    return Promise.resolve(
      [...this.users.values()].find((u) => u.phone === phone) ?? null,
    );
  }

  findById(id: string): Promise<AppUser | null> {
    return Promise.resolve(this.users.get(id) ?? null);
  }

  listMemberships(userId: string): Promise<AppMembershipView[]> {
    return Promise.resolve(this.memberships.get(userId) ?? []);
  }

  /** A user with one membership in "Apt 4B" of "Torres del Parque". */
  seed(
    phone = '+584121234567',
    membership: Partial<AppMembershipView> = {},
  ): AppUser {
    const user: AppUser = {
      id: randomUUID(),
      fullName: 'María Gómez',
      phone,
      email: null,
      createdAt: new Date('2026-01-01T00:00:00Z'),
    };
    this.users.set(user.id, user);
    this.memberships.set(user.id, [
      {
        id: randomUUID(),
        role: 'employee',
        suspended: false,
        unit: { id: randomUUID(), label: 'Apt 4B' },
        contract: {
          id: randomUUID(),
          name: 'Torres del Parque',
          timezone: 'America/Caracas',
        },
        ...membership,
      },
    ]);
    return user;
  }
}

export class InMemoryUserDeviceRepository extends UserDeviceRepository {
  rows = new Map<string, UserDevice>();

  constructor(private readonly clock: FixedClock) {
    super();
  }

  findActiveForUser(userId: string): Promise<UserDevice | null> {
    return Promise.resolve(
      [...this.rows.values()].find(
        (d) => d.userId === userId && !d.releasedAt,
      ) ?? null,
    );
  }

  findById(id: string): Promise<UserDevice | null> {
    return Promise.resolve(this.rows.get(id) ?? null);
  }

  listForUser(userId: string): Promise<UserDevice[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((d) => d.userId === userId)
        .sort((a, b) => b.boundAt.getTime() - a.boundAt.getTime()),
    );
  }

  bind(device: NewUserDevice): Promise<UserDevice> {
    const created: UserDevice = {
      ...device,
      id: randomUUID(),
      boundAt: this.clock.now(),
      lastSyncAt: null,
      releasedAt: null,
      releasedById: null,
    };
    this.rows.set(created.id, created);
    return Promise.resolve(created);
  }

  release(id: string, at: Date, releasedById: string): Promise<void> {
    this.rows.set(id, { ...this.rows.get(id)!, releasedAt: at, releasedById });
    return Promise.resolve();
  }

  recordSync(id: string, at: Date): Promise<void> {
    this.rows.set(id, { ...this.rows.get(id)!, lastSyncAt: at });
    return Promise.resolve();
  }
}

export class InMemoryAppRefreshTokenRepository extends AppRefreshTokenRepository {
  rows = new Map<string, AppRefreshToken>();

  findById(id: string): Promise<AppRefreshToken | null> {
    return Promise.resolve(this.rows.get(id) ?? null);
  }

  create(token: NewAppRefreshToken): Promise<void> {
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

  revokeAllForDevice(userDeviceId: string, at: Date): Promise<void> {
    for (const token of this.rows.values()) {
      if (token.userDeviceId === userDeviceId && !token.revokedAt) {
        this.rows.set(token.id, { ...token, revokedAt: at });
      }
    }
    return Promise.resolve();
  }

  activeForDevice(userDeviceId: string): AppRefreshToken[] {
    return [...this.rows.values()].filter(
      (t) => t.userDeviceId === userDeviceId && !t.revokedAt,
    );
  }
}

/** Records which users were locked; real locking is covered by the e2e tests. */
export class InMemoryAppUserLock extends AppUserLock {
  readonly locked: string[] = [];

  lock(userId: string): Promise<void> {
    this.locked.push(userId);
    return Promise.resolve();
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryAppAuthUnitOfWork extends AppAuthUnitOfWork {
  constructor(
    private readonly tx: AppAuthTransaction & {
      devices: InMemoryUserDeviceRepository;
      refreshTokens: InMemoryAppRefreshTokenRepository;
      audit: InMemoryAuditTrail;
    },
  ) {
    super();
  }

  async run<T>(work: (tx: AppAuthTransaction) => Promise<T>): Promise<T> {
    const devices = new Map(this.tx.devices.rows);
    const tokens = new Map(this.tx.refreshTokens.rows);
    const audit = [...this.tx.audit.entries];
    try {
      return await work(this.tx);
    } catch (error) {
      this.tx.devices.rows = devices;
      this.tx.refreshTokens.rows = tokens;
      this.tx.audit.entries.splice(0, Infinity, ...audit);
      throw error;
    }
  }
}

/** Readable tokens: "access:<userId>:<deviceId>". */
export class FakeAppAccessTokenIssuer extends AppAccessTokenIssuer {
  issue(principal: AppPrincipal): Promise<IssuedAppAccessToken> {
    return Promise.resolve({
      token: `access:${principal.userId}:${principal.deviceId}`,
      expiresIn: 900,
    });
  }

  verify(token: string): Promise<AppPrincipal | null> {
    const [kind, userId, deviceId] = token.split(':');
    return Promise.resolve(
      kind === 'access' && userId && deviceId ? { userId, deviceId } : null,
    );
  }
}

export const REFRESH_TOKEN_TTL_DAYS = 90;

/** Everything an app-auth use case needs, wired with in-memory adapters. */
export function createAppAuthTestKit() {
  const clock = new FixedClock();
  const accounts = new InMemoryAppAccountRepository();
  const devices = new InMemoryUserDeviceRepository(clock);
  const refreshTokens = new InMemoryAppRefreshTokenRepository();
  const userLock = new InMemoryAppUserLock();
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryAppAuthUnitOfWork({
    userLock,
    devices,
    refreshTokens,
    audit,
  });
  const sessions = new AppSessionIssuer(new FakeAppAccessTokenIssuer(), clock, {
    refreshTokenTtlDays: REFRESH_TOKEN_TTL_DAYS,
  });
  return {
    clock,
    accounts,
    devices,
    refreshTokens,
    userLock,
    audit,
    unitOfWork,
    sessions,
  };
}

export type AppAuthTestKit = ReturnType<typeof createAppAuthTestKit>;
