import type { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import type { GateRepository } from '../../../gates/application/ports/gate.repository.js';
import type { MembershipRepository } from '../../../memberships/application/ports/membership.repository.js';
import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { UnitRepository } from '../../../units/application/ports/unit.repository.js';
import type { RestrictionRepository } from './restriction.repository.js';

/**
 * Repositories bound to a single transaction. Contracts, units, gates and memberships
 * are read-only here: they validate the target and the gate.
 */
export interface RestrictionsTransaction {
  contracts: ContractRepository;
  units: UnitRepository;
  gates: GateRepository;
  memberships: MembershipRepository;
  restrictions: RestrictionRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class RestrictionsUnitOfWork {
  abstract run<T>(
    work: (tx: RestrictionsTransaction) => Promise<T>,
  ): Promise<T>;
}
