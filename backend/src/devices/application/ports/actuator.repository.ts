import type { Actuator } from '../../domain/actuator.js';

export type ActuatorChanges = Partial<
  Pick<Actuator, 'ipAddress' | 'networkId'>
>;

/** Deleted for real, like controllers (see ControllerDeviceRepository). */
export abstract class ActuatorRepository {
  abstract findById(contractId: string, id: string): Promise<Actuator | null>;
  /** Ordered by IP address. */
  abstract listByContract(contractId: string): Promise<Actuator[]>;
  /** Actuators anchored to the network. */
  abstract listByNetwork(networkId: string): Promise<Actuator[]>;
  abstract existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean>;
  abstract create(actuator: {
    contractId: string;
    gateId: string;
    ipAddress: string;
    networkId: string | null;
  }): Promise<Actuator>;
  abstract update(id: string, changes: ActuatorChanges): Promise<Actuator>;
  /** Also removes the actuator's links. */
  abstract delete(id: string): Promise<void>;
}
