import type { DevicePlatform, UserDevice } from '../../domain/user-device.js';

export interface NewUserDevice {
  userId: string;
  deviceIdentifier: string;
  deviceName: string | null;
  platform: DevicePlatform;
}

export abstract class UserDeviceRepository {
  /** The device the user is bound to, if any (at most one, by a partial unique index). */
  abstract findActiveForUser(userId: string): Promise<UserDevice | null>;
  abstract findById(id: string): Promise<UserDevice | null>;
  /** Every device the user has been bound to, newest first. */
  abstract listForUser(userId: string): Promise<UserDevice[]>;
  abstract bind(device: NewUserDevice): Promise<UserDevice>;
  abstract release(id: string, at: Date, releasedById: string): Promise<void>;
  /** Shown in the CMS, to see when a phone last got fresh permissions. */
  abstract recordSync(id: string, at: Date): Promise<void>;
}
