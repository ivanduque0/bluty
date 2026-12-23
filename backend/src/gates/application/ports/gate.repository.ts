import type { Gate, GateType } from '../../domain/gate.js';

/** Every method ignores soft-deleted gates. */
export abstract class GateRepository {
  abstract findActiveById(
    contractId: string,
    gateId: string,
  ): Promise<Gate | null>;
  /**
   * Like findActiveById, but also locks the gate's row until the transaction ends, so
   * deleting a gate and installing an actuator on it can't interleave.
   */
  abstract lockActiveById(
    contractId: string,
    gateId: string,
  ): Promise<Gate | null>;
  /** Whether an actuator (ESP-01) is installed on the gate. */
  abstract hasActuator(gateId: string): Promise<boolean>;
  /** Ordered by name. */
  abstract listActiveByContract(contractId: string): Promise<Gate[]>;
  abstract existsActiveName(
    contractId: string,
    name: string,
    exceptGateId?: string,
  ): Promise<boolean>;
  /** Throws GateNameTakenError if an active gate of the contract already has the name. */
  abstract create(gate: {
    contractId: string;
    name: string;
    type: GateType;
  }): Promise<Gate>;
  /** Throws GateNameTakenError if an active gate of the contract already has the name. */
  abstract update(
    id: string,
    changes: { name: string; type: GateType },
  ): Promise<Gate>;
  abstract softDelete(id: string, at: Date): Promise<void>;
}
