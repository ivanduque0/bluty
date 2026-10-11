import type { MembershipRole } from '../../../access/domain/access-policy.js';
import type { AppProfile } from '../../application/use-cases/get-app-profile.use-case.js';
import type { DevicePlatform, UserDevice } from '../../domain/user-device.js';

export class AppProfileUserDto {
  /** @example "8a6c4e2f-1b3d-4f5a-9c7e-0d2b4f6a8c1e" */
  id: string;

  /** @example "María Gómez" */
  fullName: string;

  /** @example "+584121234567" */
  phone: string;

  /** @example "maria@example.com" */
  email: string | null;
}

/** The device this session belongs to. Its identifier is never returned. */
export class AppProfileDeviceDto {
  /** @example "6b8d0f2a-4c6e-4a8b-9d1f-3e5a7c9e1b3d" */
  id: string;

  /** @example "iPhone 15 de María" */
  name: string | null;

  platform: DevicePlatform;

  boundAt: Date;
}

export class AppMembershipUnitDto {
  /** @example "9b2c4d6e-8f0a-4b1c-9d3e-5f7a9b1c3d5e" */
  id: string;

  /** @example "Apt 4B" */
  label: string;
}

export class AppMembershipContractDto {
  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  id: string;

  /** @example "Torres del Parque" */
  name: string;

  /** @example "America/Caracas" */
  timezone: string;
}

export class AppMembershipDto {
  /** @example "1d3f5b7a-9c2e-4d6f-8a1b-3c5e7f9a2b4d" */
  id: string;

  role: MembershipRole;

  /** The member can use the app; opening shows that their access is suspended. */
  suspended: boolean;

  unit: AppMembershipUnitDto;

  contract: AppMembershipContractDto;
}

export class AppProfileDto {
  user: AppProfileUserDto;

  device: AppProfileDeviceDto;

  /** Ordered by building name, then unit label. */
  memberships: AppMembershipDto[];

  static from({ user, device, memberships }: AppProfile): AppProfileDto {
    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        phone: user.phone,
        email: user.email,
      },
      device: {
        id: device.id,
        name: device.deviceName,
        platform: device.platform,
        boundAt: device.boundAt,
      },
      memberships,
    };
  }
}

/** A phone an app user has been bound to, as shown in the CMS. Its identifier is not shown. */
export class UserDeviceDto {
  /** @example "6b8d0f2a-4c6e-4a8b-9d1f-3e5a7c9e1b3d" */
  id: string;

  /** @example "iPhone 15 de María" */
  name: string | null;

  platform: DevicePlatform;

  boundAt: Date;

  /** Last time the app synced from this device. */
  lastSyncAt: Date | null;

  /** Null while this is the user's active device. */
  releasedAt: Date | null;

  /** CMS user who released it. */
  releasedById: string | null;

  static from(device: UserDevice): UserDeviceDto {
    return {
      id: device.id,
      name: device.deviceName,
      platform: device.platform,
      boundAt: device.boundAt,
      lastSyncAt: device.lastSyncAt,
      releasedAt: device.releasedAt,
      releasedById: device.releasedById,
    };
  }
}
