import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { ContractRepository } from './contract.repository.js';

/** Repositories bound to a single transaction. */
export interface ContractsTransaction {
  contracts: ContractRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class ContractsUnitOfWork {
  abstract run<T>(work: (tx: ContractsTransaction) => Promise<T>): Promise<T>;
}
