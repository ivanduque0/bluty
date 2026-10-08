import type { Gate } from '../../domain/gate.js';

/** Every method ignores soft-deleted gates. */
export abstract class GateRepository {
  abstract findActiveById(
    contractId: string,
    gateId: string,
  ): Promise<Gate | null>;
  /** Ordered by name. */
  abstract listActiveByContract(contractId: string): Promise<Gate[]>;
  abstract existsActiveName(
    contractId: string,
    name: string,
    exceptGateId?: string,
  ): Promise<boolean>;
  /** Throws GateNameTakenError if an active gate of the contract already has the name. */
  abstract create(gate: { contractId: string; name: string }): Promise<Gate>;
  /** Throws GateNameTakenError if an active gate of the contract already has the name. */
  abstract rename(id: string, name: string): Promise<Gate>;
  abstract softDelete(id: string, at: Date): Promise<void>;
}
