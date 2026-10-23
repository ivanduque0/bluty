import type {
  Connectivity,
  ControllerDevice,
} from '../../domain/controller-device.js';

export interface NewControllerDevice {
  id: string;
  contractId: string;
  name: string;
  description: string | null;
  ipAddress: string;
  networkId: string | null;
  bleName: string;
  connectivity: Connectivity;
  thingName: string | null;
  secretEncrypted: string;
}

export type ControllerChanges = Partial<
  Pick<
    ControllerDevice,
    | 'name'
    | 'description'
    | 'ipAddress'
    | 'networkId'
    | 'connectivity'
    | 'thingName'
  >
>;

/**
 * Devices are deleted for real, not soft-deleted: no history points to them (access events
 * reference gates, not devices), and the audit log keeps a snapshot of what was deleted.
 */
export abstract class ControllerDeviceRepository {
  abstract findById(
    contractId: string,
    id: string,
  ): Promise<ControllerDevice | null>;
  /** Ordered by name. */
  abstract listByContract(contractId: string): Promise<ControllerDevice[]>;
  /** Controllers anchored to the network. */
  abstract listByNetwork(networkId: string): Promise<ControllerDevice[]>;
  abstract existsName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean>;
  abstract existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean>;
  abstract create(controller: NewControllerDevice): Promise<ControllerDevice>;
  abstract update(
    id: string,
    changes: ControllerChanges,
  ): Promise<ControllerDevice>;
  abstract replaceSecret(id: string, secretEncrypted: string): Promise<void>;
  /** Only for provisioning the device (ADR-0013); everything else stays without it. */
  abstract findSecretEncrypted(id: string): Promise<string | null>;
  /** Also removes the controller's links. */
  abstract delete(id: string): Promise<void>;
}
