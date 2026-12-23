import { randomUUID } from 'node:crypto';
import {
  InMemoryContractRepository,
  seedContract,
} from '../../../contracts/application/testing/in-memory-contracts.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import { GateNameTakenError } from '../../domain/gate-errors.js';
import type { Gate, GateType } from '../../domain/gate.js';
import { GateRepository } from '../ports/gate.repository.js';
import {
  GatesUnitOfWork,
  type GatesTransaction,
} from '../ports/gates-unit-of-work.js';

/** In-memory adapters for unit-testing gates use cases without a database. */

export class InMemoryGateRepository extends GateRepository {
  /** Gates with an actuator installed; tests add to it directly. */
  readonly withActuator = new Set<string>();
  /** Gates whose row was locked; real locking is covered by the e2e tests. */
  readonly locked: string[] = [];

  constructor(
    readonly rows = new Map<string, Gate>(),
    private readonly clock = new FixedClock(),
  ) {
    super();
  }

  findActiveById(contractId: string, id: string): Promise<Gate | null> {
    const row = this.rows.get(id);
    return Promise.resolve(
      row && row.contractId === contractId && !row.deletedAt ? row : null,
    );
  }

  lockActiveById(contractId: string, id: string): Promise<Gate | null> {
    this.locked.push(id);
    return this.findActiveById(contractId, id);
  }

  hasActuator(gateId: string): Promise<boolean> {
    return Promise.resolve(this.withActuator.has(gateId));
  }

  listActiveByContract(contractId: string): Promise<Gate[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => row.contractId === contractId && !row.deletedAt)
        .sort((a, b) => a.name.localeCompare(b.name)),
    );
  }

  existsActiveName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean> {
    return Promise.resolve(this.taken(contractId, name, exceptId));
  }

  create(input: {
    contractId: string;
    name: string;
    type: GateType;
  }): Promise<Gate> {
    // Mirrors the partial unique index: unique among the contract's active rows.
    if (this.taken(input.contractId, input.name))
      throw new GateNameTakenError();
    const now = this.clock.now();
    const created: Gate = {
      ...input,
      id: randomUUID(),
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    };
    this.rows.set(created.id, created);
    return Promise.resolve(created);
  }

  update(id: string, changes: { name: string; type: GateType }): Promise<Gate> {
    const current = this.rows.get(id)!;
    if (this.taken(current.contractId, changes.name, id))
      throw new GateNameTakenError();
    const updated = { ...current, ...changes, updatedAt: this.clock.now() };
    this.rows.set(id, updated);
    return Promise.resolve(updated);
  }

  softDelete(id: string, at: Date): Promise<void> {
    this.rows.set(id, { ...this.rows.get(id)!, deletedAt: at });
    return Promise.resolve();
  }

  private taken(contractId: string, name: string, exceptId?: string): boolean {
    return [...this.rows.values()].some(
      (row) =>
        row.contractId === contractId &&
        !row.deletedAt &&
        row.name === name &&
        row.id !== exceptId,
    );
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryGatesUnitOfWork extends GatesUnitOfWork {
  constructor(
    private readonly contracts: InMemoryContractRepository,
    private readonly gates: InMemoryGateRepository,
    private readonly audit: InMemoryAuditTrail,
  ) {
    super();
  }

  async run<T>(work: (tx: GatesTransaction) => Promise<T>): Promise<T> {
    const rows = new Map(this.gates.rows);
    const audit = [...this.audit.entries];
    try {
      return await work({
        contracts: this.contracts,
        gates: this.gates,
        audit: this.audit,
      });
    } catch (error) {
      this.gates.rows.clear();
      for (const [id, row] of rows) this.gates.rows.set(id, row);
      this.audit.entries.splice(0, Infinity, ...audit);
      throw error;
    }
  }
}

/** Everything a gates use case needs, with an active contract already created. */
export async function createGatesTestKit() {
  const clock = new FixedClock();
  const contracts = new InMemoryContractRepository(new Map(), clock);
  const gates = new InMemoryGateRepository(new Map(), clock);
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryGatesUnitOfWork(contracts, gates, audit);
  const contract = await seedContract(contracts);
  return { clock, contracts, gates, audit, unitOfWork, contract };
}

export type GatesTestKit = Awaited<ReturnType<typeof createGatesTestKit>>;
