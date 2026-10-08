import type { Contract, MemberLimits } from '../../domain/contract.js';

export interface NewContract extends MemberLimits {
  name: string;
  address: string | null;
  timezone: string;
}

export type ContractChanges = Partial<NewContract>;

/** Every method ignores soft-deleted contracts. */
export abstract class ContractRepository {
  abstract findActiveById(id: string): Promise<Contract | null>;
  /** Ordered by name. */
  abstract listActive(): Promise<Contract[]>;
  abstract create(contract: NewContract): Promise<Contract>;
  abstract update(id: string, changes: ContractChanges): Promise<Contract>;
  abstract softDelete(id: string, at: Date): Promise<void>;
}
