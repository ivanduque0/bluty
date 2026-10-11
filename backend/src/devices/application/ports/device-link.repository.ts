import type { DeviceLink } from '../../domain/device-link.js';

/** Removed together with either device (ON DELETE CASCADE). */
export abstract class DeviceLinkRepository {
  abstract find(
    controllerId: string,
    actuatorId: string,
  ): Promise<DeviceLink | null>;
  /** Ordered by creation. */
  abstract listForController(controllerId: string): Promise<DeviceLink[]>;
  abstract create(link: {
    controllerId: string;
    actuatorId: string;
    localKeyEncrypted: string;
  }): Promise<DeviceLink>;
  abstract replaceKey(
    controllerId: string,
    actuatorId: string,
    localKeyEncrypted: string,
  ): Promise<void>;
  abstract delete(controllerId: string, actuatorId: string): Promise<void>;
}
