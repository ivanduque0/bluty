import { randomUUID } from 'node:crypto';
import {
  InMemoryContractRepository,
  seedContract,
} from '../../../contracts/application/testing/in-memory-contracts.js';
import type { MemberLimits } from '../../../contracts/domain/contract.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import { InMemoryUnitRepository } from '../../../units/application/testing/in-memory-units.js';
import {
  AppUserEmailTakenError,
  MemberAlreadyInUnitError,
} from '../../domain/membership-errors.js';
import type {
  AppUser,
  Membership,
  MembershipRole,
  MembershipWithUser,
} from '../../domain/membership.js';
import {
  AppUserRepository,
  type NewAppUser,
} from '../ports/app-user.repository.js';
import {
  MembershipRepository,
  type MembershipAccessChanges,
  type NewMembership,
  type SuspensionActor,
} from '../ports/membership.repository.js';
import {
  MembershipsUnitOfWork,
  UnitLock,
  type MembershipsTransaction,
} from '../ports/memberships-unit-of-work.js';

/** In-memory adapters for unit-testing memberships use cases without a database. */

export class InMemoryAppUserRepository extends AppUserRepository {
  constructor(
    readonly rows = new Map<string, AppUser>(),
    private readonly clock = new FixedClock(),
  ) {
    super();
  }

  findByPhone(phone: string): Promise<AppUser | null> {
    return Promise.resolve(
      [...this.rows.values()].find((user) => user.phone === phone) ?? null,
    );
  }

  existsByEmail(email: string): Promise<boolean> {
    return Promise.resolve(
      [...this.rows.values()].some((user) => user.email === email),
    );
  }

  create(user: NewAppUser): Promise<AppUser> {
    const taken = [...this.rows.values()].some(
      (row) =>
        row.phone === user.phone || (user.email && row.email === user.email),
    );
    if (taken) throw new AppUserEmailTakenError();
    const created: AppUser = {
      ...user,
      id: randomUUID(),
      createdAt: this.clock.now(),
    };
    this.rows.set(created.id, created);
    return Promise.resolve(created);
  }
}

export class InMemoryMembershipRepository extends MembershipRepository {
  constructor(
    private readonly users: InMemoryAppUserRepository,
    readonly rows = new Map<string, Membership>(),
    private readonly clock = new FixedClock(),
  ) {
    super();
  }

  findActive(unitId: string, membershipId: string): Promise<Membership | null> {
    const row = this.rows.get(membershipId);
    return Promise.resolve(
      row && row.unitId === unitId && !row.deletedAt ? row : null,
    );
  }

  findActiveForUser(
    unitId: string,
    userId: string,
  ): Promise<Membership | null> {
    return Promise.resolve(
      this.active(unitId).find((row) => row.userId === userId) ?? null,
    );
  }

  listActiveByUnit(unitId: string): Promise<MembershipWithUser[]> {
    return Promise.resolve(
      this.active(unitId)
        .map((row) => this.withUser(row))
        .sort((a, b) => a.user.fullName.localeCompare(b.user.fullName)),
    );
  }

  countActiveByRole(unitId: string, role: MembershipRole): Promise<number> {
    return Promise.resolve(
      this.active(unitId).filter((row) => row.role === role).length,
    );
  }

  existsActiveForUser(unitId: string, userId: string): Promise<boolean> {
    return Promise.resolve(
      this.active(unitId).some((row) => row.userId === userId),
    );
  }

  create(membership: NewMembership): Promise<MembershipWithUser> {
    // Mirrors the partial unique index on (unit_id, user_id) for active rows.
    if (
      this.active(membership.unitId).some(
        (row) => row.userId === membership.userId,
      )
    ) {
      throw new MemberAlreadyInUnitError();
    }
    const created: Membership = {
      ...membership,
      id: randomUUID(),
      suspendedAt: null,
      suspendedByType: null,
      suspendedById: null,
      createdAt: this.clock.now(),
      deletedAt: null,
    };
    this.rows.set(created.id, created);
    return Promise.resolve(this.withUser(created));
  }

  updateAccess(
    id: string,
    changes: MembershipAccessChanges,
  ): Promise<MembershipWithUser> {
    return Promise.resolve(this.change(id, changes));
  }

  suspend(
    id: string,
    at: Date,
    by: SuspensionActor,
  ): Promise<MembershipWithUser> {
    return Promise.resolve(
      this.change(id, {
        suspendedAt: at,
        suspendedByType: by.type,
        suspendedById: by.id,
      }),
    );
  }

  reactivate(id: string): Promise<MembershipWithUser> {
    return Promise.resolve(
      this.change(id, {
        suspendedAt: null,
        suspendedByType: null,
        suspendedById: null,
      }),
    );
  }

  softDelete(id: string, at: Date): Promise<void> {
    this.change(id, { deletedAt: at });
    return Promise.resolve();
  }

  private active(unitId: string): Membership[] {
    return [...this.rows.values()].filter(
      (row) => row.unitId === unitId && !row.deletedAt,
    );
  }

  private change(id: string, changes: Partial<Membership>): MembershipWithUser {
    const updated = { ...this.rows.get(id)!, ...changes };
    this.rows.set(id, updated);
    return this.withUser(updated);
  }

  private withUser(membership: Membership): MembershipWithUser {
    return { ...membership, user: this.users.rows.get(membership.userId)! };
  }
}

/** Records which units were locked; real locking is covered by the e2e tests. */
export class InMemoryUnitLock extends UnitLock {
  readonly locked: string[] = [];

  lock(unitId: string): Promise<void> {
    this.locked.push(unitId);
    return Promise.resolve();
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryMembershipsUnitOfWork extends MembershipsUnitOfWork {
  constructor(
    private readonly tx: MembershipsTransaction & {
      users: InMemoryAppUserRepository;
      memberships: InMemoryMembershipRepository;
      audit: InMemoryAuditTrail;
    },
  ) {
    super();
  }

  async run<T>(work: (tx: MembershipsTransaction) => Promise<T>): Promise<T> {
    const users = new Map(this.tx.users.rows);
    const memberships = new Map(this.tx.memberships.rows);
    const audit = [...this.tx.audit.entries];
    try {
      return await work(this.tx);
    } catch (error) {
      restore(this.tx.users.rows, users);
      restore(this.tx.memberships.rows, memberships);
      this.tx.audit.entries.splice(0, Infinity, ...audit);
      throw error;
    }
  }
}

function restore<K, V>(target: Map<K, V>, source: Map<K, V>): void {
  target.clear();
  for (const [key, value] of source) target.set(key, value);
}

/** Everything a memberships use case needs, with an active contract and unit. */
export async function createMembershipsTestKit(
  limits: Partial<MemberLimits> = {},
) {
  const clock = new FixedClock();
  const contracts = new InMemoryContractRepository(new Map(), clock);
  const units = new InMemoryUnitRepository(new Map(), clock);
  const users = new InMemoryAppUserRepository(new Map(), clock);
  const memberships = new InMemoryMembershipRepository(users, new Map(), clock);
  const unitLock = new InMemoryUnitLock();
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryMembershipsUnitOfWork({
    contracts,
    units,
    unitLock,
    users,
    memberships,
    audit,
  });
  const contract = await seedContract(contracts, limits);
  const unit = await units.create({ contractId: contract.id, label: 'Apt 4B' });

  return {
    clock,
    contracts,
    units,
    users,
    memberships,
    unitLock,
    audit,
    unitOfWork,
    contract,
    unit,
  };
}

export type MembershipsTestKit = Awaited<
  ReturnType<typeof createMembershipsTestKit>
>;
