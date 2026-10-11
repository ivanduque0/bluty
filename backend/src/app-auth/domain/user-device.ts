import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

export const DEVICE_PLATFORMS = ['ios', 'android'] as const;
export type DevicePlatform = (typeof DEVICE_PLATFORMS)[number];

/**
 * The phone an app user is logged in on (ADR-0007). One active device per user; released
 * devices are kept as history. The identifier is compared on the server and never returned
 * to clients.
 */
export interface UserDevice {
  id: string;
  userId: string;
  /** ANDROID_ID on Android; app-generated UUID in the Keychain on iOS. */
  deviceIdentifier: string;
  /** e.g. "iPhone 15 de María", shown in the CMS. */
  deviceName: string | null;
  platform: DevicePlatform;
  boundAt: Date;
  lastSyncAt: Date | null;
  releasedAt: Date | null;
  releasedById: string | null;
}

/** Never includes the identifier. */
export function userDeviceSnapshot(device: UserDevice): AuditSnapshot {
  return {
    id: device.id,
    userId: device.userId,
    deviceName: device.deviceName,
    platform: device.platform,
    boundAt: device.boundAt.toISOString(),
  };
}
