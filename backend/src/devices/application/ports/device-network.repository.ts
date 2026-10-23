import type { DeviceNetwork } from '../../domain/device-network.js';

export interface NewDeviceNetwork {
  contractId: string;
  name: string;
  ssid: string;
  passwordEncrypted: string;
  netmask: string;
  gateway: string;
}

export type DeviceNetworkChanges = Partial<
  Pick<
    NewDeviceNetwork,
    'name' | 'ssid' | 'passwordEncrypted' | 'netmask' | 'gateway'
  >
>;

/**
 * Deleted for real, like devices: nothing refers to a network once its devices have moved
 * (the foreign keys from controller and actuator are ON DELETE RESTRICT).
 */
export abstract class DeviceNetworkRepository {
  abstract findById(
    contractId: string,
    id: string,
  ): Promise<DeviceNetwork | null>;
  /** Ordered by name. */
  abstract listByContract(contractId: string): Promise<DeviceNetwork[]>;
  abstract existsName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean>;
  abstract create(network: NewDeviceNetwork): Promise<DeviceNetwork>;
  abstract update(
    id: string,
    changes: DeviceNetworkChanges,
  ): Promise<DeviceNetwork>;
  /** Only for handing the password out (ADR-0014); everything else stays without it. */
  abstract findPasswordEncrypted(id: string): Promise<string | null>;
  abstract delete(id: string): Promise<void>;
}
