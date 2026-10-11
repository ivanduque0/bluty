import { Injectable } from '@nestjs/common';
import type { AppUser } from '../../../memberships/domain/membership.js';
import { AppUserNotFoundError } from '../../domain/app-auth-errors.js';
import type { UserDevice } from '../../domain/user-device.js';
import type { AppPrincipal } from '../ports/app-access-token-issuer.js';
import {
  AppAccountRepository,
  type AppMembershipView,
} from '../ports/app-account.repository.js';
import { UserDeviceRepository } from '../ports/user-device.repository.js';

export interface AppProfile {
  user: AppUser;
  device: UserDevice;
  memberships: AppMembershipView[];
}

/** The logged-in user, their device and their memberships: the base of the app's sync. */
@Injectable()
export class GetAppProfileUseCase {
  constructor(
    private readonly accounts: AppAccountRepository,
    private readonly devices: UserDeviceRepository,
  ) {}

  async execute(principal: AppPrincipal): Promise<AppProfile> {
    const [user, device, memberships] = await Promise.all([
      this.accounts.findById(principal.userId),
      this.devices.findById(principal.deviceId),
      this.accounts.listMemberships(principal.userId),
    ]);
    // The guard already checked the device; a missing user would be a deleted account.
    if (!user || !device) throw new AppUserNotFoundError();
    return { user, device, memberships };
  }
}
