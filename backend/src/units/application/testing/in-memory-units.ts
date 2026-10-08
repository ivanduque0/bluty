import { randomUUID } from 'node:crypto';
import {
  InMemoryContractRepository,
  seedContract,
} from '../../../contracts/application/testing/in-memory-contracts.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import { UnitLabelTakenError } from '../../domain/unit-errors.js';
import type { Unit } from '../../domain/unit.js';
import { UnitRepository } from '../ports/unit.repository.js';
import {
  UnitsUnitOfWork,
  type UnitsTransaction,
} from '../ports/units-unit-of-work.js';

/** In-memory adapters for unit-testing units use cases without a database. */

export class InMemoryUnitRepository extends UnitRepository {
  constructor(
    readonly rows = new Map<string, Unit>(),
    private readonly clock = new FixedClock(),
  ) {
    super();
  }

  findActiveById(contractId: string, id: string): Promise<Unit | null> {
    const row = this.rows.get(id);
    return Promise.resolve(
      row && row.contractId === contractId && !row.deletedAt ? row : null,
    );
  }

  listActiveByContract(contractId: string): Promise<Unit[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => row.contractId === contractId && !row.deletedAt)
        .sort((a, b) => a.label.localeCompare(b.label)),
    );
  }

  existsActiveLabel(
    contractId: string,
    label: string,
    exceptId?: string,
  ): Promise<boolean> {
    return Promise.resolve(this.taken(contractId, label, exceptId));
  }

  create(input: { contractId: string; label: string }): Promise<Unit> {
    // Mirrors the partial unique index: unique among the contract's active rows.
    if (this.taken(input.contractId, input.label))
      throw new UnitLabelTakenError();
    const now = this.clock.now();
    const created: Unit = {
      ...input,
      id: randomUUID(),
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    };
    this.rows.set(created.id, created);
    return Promise.resolve(created);
  }

  rename(id: string, label: string): Promise<Unit> {
    const current = this.rows.get(id)!;
    if (this.taken(current.contractId, label, id))
      throw new UnitLabelTakenError();
    const updated = { ...current, label, updatedAt: this.clock.now() };
    this.rows.set(id, updated);
    return Promise.resolve(updated);
  }

  softDelete(id: string, at: Date): Promise<void> {
    this.rows.set(id, { ...this.rows.get(id)!, deletedAt: at });
    return Promise.resolve();
  }

  private taken(contractId: string, label: string, exceptId?: string): boolean {
    return [...this.rows.values()].some(
      (row) =>
        row.contractId === contractId &&
        !row.deletedAt &&
        row.label === label &&
        row.id !== exceptId,
    );
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryUnitsUnitOfWork extends UnitsUnitOfWork {
  constructor(
    private readonly contracts: InMemoryContractRepository,
    private readonly units: InMemoryUnitRepository,
    private readonly audit: InMemoryAuditTrail,
  ) {
    super();
  }

  async run<T>(work: (tx: UnitsTransaction) => Promise<T>): Promise<T> {
    const rows = new Map(this.units.rows);
    const audit = [...this.audit.entries];
    try {
      return await work({
        contracts: this.contracts,
        units: this.units,
        audit: this.audit,
      });
    } catch (error) {
      this.units.rows.clear();
      for (const [id, row] of rows) this.units.rows.set(id, row);
      this.audit.entries.splice(0, Infinity, ...audit);
      throw error;
    }
  }
}

/** Everything a units use case needs, with an active contract already created. */
export async function createUnitsTestKit() {
  const clock = new FixedClock();
  const contracts = new InMemoryContractRepository(new Map(), clock);
  const units = new InMemoryUnitRepository(new Map(), clock);
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryUnitsUnitOfWork(contracts, units, audit);
  const contract = await seedContract(contracts);
  return { clock, contracts, units, audit, unitOfWork, contract };
}

export type UnitsTestKit = Awaited<ReturnType<typeof createUnitsTestKit>>;
