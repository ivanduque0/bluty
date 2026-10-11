import type { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { UnitRepository } from '../../../units/application/ports/unit.repository.js';
import type { AppUserRepository } from './app-user.repository.js';
import type { MembershipRepository } from './membership.repository.js';

/** Serialises changes to a unit's members (row lock), so limits can't be exceeded by races. */
export abstract class UnitLock {
  abstract lock(unitId: string): Promise<void>;
}

/** Repositories bound to a single transaction. */
export interface MembershipsTransaction {
  /** Read-only use: checking the contract is active and reading its member limits. */
  contracts: ContractRepository;
  /** Read-only use: checking the unit is active. */
  units: UnitRepository;
  unitLock: UnitLock;
  users: AppUserRepository;
  memberships: MembershipRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class MembershipsUnitOfWork {
  abstract run<T>(work: (tx: MembershipsTransaction) => Promise<T>): Promise<T>;
}
