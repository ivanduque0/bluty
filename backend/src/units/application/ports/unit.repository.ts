import type { Unit } from '../../domain/unit.js';

/** Every method ignores soft-deleted units. */
export abstract class UnitRepository {
  abstract findActiveById(
    contractId: string,
    unitId: string,
  ): Promise<Unit | null>;
  /** Ordered by label. */
  abstract listActiveByContract(contractId: string): Promise<Unit[]>;
  abstract existsActiveLabel(
    contractId: string,
    label: string,
    exceptUnitId?: string,
  ): Promise<boolean>;
  /** Throws UnitLabelTakenError if an active unit of the contract already has the label. */
  abstract create(unit: { contractId: string; label: string }): Promise<Unit>;
  /** Throws UnitLabelTakenError if an active unit of the contract already has the label. */
  abstract rename(id: string, label: string): Promise<Unit>;
  abstract softDelete(id: string, at: Date): Promise<void>;
}
