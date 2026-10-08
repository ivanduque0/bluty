import { randomUUID } from 'node:crypto';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import type { Contract } from '../../domain/contract.js';
import {
  ContractRepository,
  type ContractChanges,
  type NewContract,
} from '../ports/contract.repository.js';
import {
  ContractsUnitOfWork,
  type ContractsTransaction,
} from '../ports/contracts-unit-of-work.js';

/** In-memory adapters for unit-testing contracts use cases without a database. */

export class InMemoryContractRepository extends ContractRepository {
  constructor(
    readonly rows = new Map<string, Contract>(),
    private readonly clock = new FixedClock(),
  ) {
    super();
  }

  findActiveById(id: string): Promise<Contract | null> {
    const row = this.rows.get(id);
    return Promise.resolve(row && !row.deletedAt ? row : null);
  }

  listActive(): Promise<Contract[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => !row.deletedAt)
        .sort((a, b) => a.name.localeCompare(b.name)),
    );
  }

  create(contract: NewContract): Promise<Contract> {
    const now = this.clock.now();
    const created: Contract = {
      ...contract,
      id: randomUUID(),
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    };
    this.rows.set(created.id, created);
    return Promise.resolve(created);
  }

  update(id: string, changes: ContractChanges): Promise<Contract> {
    const updated = {
      ...this.rows.get(id)!,
      ...changes,
      updatedAt: this.clock.now(),
    };
    this.rows.set(id, updated);
    return Promise.resolve(updated);
  }

  softDelete(id: string, at: Date): Promise<void> {
    this.rows.set(id, { ...this.rows.get(id)!, deletedAt: at });
    return Promise.resolve();
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryContractsUnitOfWork extends ContractsUnitOfWork {
  constructor(
    private readonly contracts: InMemoryContractRepository,
    private readonly audit: InMemoryAuditTrail,
  ) {
    super();
  }

  async run<T>(work: (tx: ContractsTransaction) => Promise<T>): Promise<T> {
    const contracts = new Map(this.contracts.rows);
    const audit = [...this.audit.entries];
    try {
      return await work({ contracts: this.contracts, audit: this.audit });
    } catch (error) {
      this.contracts.rows.clear();
      for (const [id, row] of contracts) this.contracts.rows.set(id, row);
      this.audit.entries.splice(0, Infinity, ...audit);
      throw error;
    }
  }
}

/** Test helper: an active contract with default limits. */
export function seedContract(
  contracts: InMemoryContractRepository,
  overrides: Partial<NewContract> = {},
): Promise<Contract> {
  return contracts.create({
    name: 'Torres del Parque',
    address: null,
    timezone: 'America/Bogota',
    maxPrimaryPerUnit: 2,
    maxSecondaryPerUnit: 2,
    maxEmployeePerUnit: 2,
    ...overrides,
  });
}

/** Everything a contracts use case needs, wired with in-memory adapters. */
export function createContractsTestKit() {
  const clock = new FixedClock();
  const contracts = new InMemoryContractRepository(new Map(), clock);
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryContractsUnitOfWork(contracts, audit);
  return { clock, contracts, audit, unitOfWork };
}

export type ContractsTestKit = ReturnType<typeof createContractsTestKit>;
