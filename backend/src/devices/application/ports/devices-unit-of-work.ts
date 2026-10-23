import type { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import type { GateRepository } from '../../../gates/application/ports/gate.repository.js';
import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { ActuatorRepository } from './actuator.repository.js';
import type { ControllerDeviceRepository } from './controller-device.repository.js';
import type { DeviceLinkRepository } from './device-link.repository.js';
import type { DeviceNetworkRepository } from './device-network.repository.js';

/**
 * Serialises device changes within a contract (row lock on the contract). IP addresses must
 * be unique across two tables, which no index can enforce, so checking and writing must not
 * interleave with another request.
 */
export abstract class ContractLock {
  abstract lock(contractId: string): Promise<void>;
}

/** Repositories bound to a single transaction. */
export interface DevicesTransaction {
  /** Read-only use: checking that the contract is active. */
  contracts: ContractRepository;
  contractLock: ContractLock;
  /** Locking the gate an actuator is installed on, and checking it has none yet. */
  gates: GateRepository;
  controllers: ControllerDeviceRepository;
  actuators: ActuatorRepository;
  links: DeviceLinkRepository;
  networks: DeviceNetworkRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class DevicesUnitOfWork {
  abstract run<T>(work: (tx: DevicesTransaction) => Promise<T>): Promise<T>;
}
