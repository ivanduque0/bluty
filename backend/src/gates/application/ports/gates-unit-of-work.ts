import type { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { GateRepository } from './gate.repository.js';

/** Repositories bound to a single transaction. */
export interface GatesTransaction {
  /** Read-only use: checking that the contract is active. */
  contracts: ContractRepository;
  gates: GateRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class GatesUnitOfWork {
  abstract run<T>(work: (tx: GatesTransaction) => Promise<T>): Promise<T>;
}
