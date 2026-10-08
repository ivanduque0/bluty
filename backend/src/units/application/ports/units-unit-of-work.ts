import type { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { UnitRepository } from './unit.repository.js';

/** Repositories bound to a single transaction. */
export interface UnitsTransaction {
  /** Read-only use: checking that the contract is active. */
  contracts: ContractRepository;
  units: UnitRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class UnitsUnitOfWork {
  abstract run<T>(work: (tx: UnitsTransaction) => Promise<T>): Promise<T>;
}
