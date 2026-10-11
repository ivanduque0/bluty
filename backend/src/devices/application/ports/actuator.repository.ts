import type { Actuator } from '../../domain/actuator.js';

/** Deleted for real, like controllers (see ControllerDeviceRepository). */
export abstract class ActuatorRepository {
  abstract findById(contractId: string, id: string): Promise<Actuator | null>;
  /** Ordered by IP address. */
  abstract listByContract(contractId: string): Promise<Actuator[]>;
  abstract existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean>;
  abstract create(actuator: {
    contractId: string;
    gateId: string;
    ipAddress: string;
  }): Promise<Actuator>;
  abstract updateIpAddress(id: string, ipAddress: string): Promise<Actuator>;
  /** Also removes the actuator's links. */
  abstract delete(id: string): Promise<void>;
}
