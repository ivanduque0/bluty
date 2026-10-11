import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  AppUserNotFoundError,
  NoActiveDeviceError,
} from '../../domain/app-auth-errors.js';
import {
  userDeviceSnapshot,
  type UserDevice,
} from '../../domain/user-device.js';
import { AppAccountRepository } from '../ports/app-account.repository.js';
import { AppAuthUnitOfWork } from '../ports/app-auth-unit-of-work.js';
import { UserDeviceRepository } from '../ports/user-device.repository.js';

const ENTITY = 'user_device';

/** Devices an app user has been bound to, newest first (for support in the CMS). */
@Injectable()
export class ListUserDevicesUseCase {
  constructor(
    private readonly accounts: AppAccountRepository,
    private readonly devices: UserDeviceRepository,
  ) {}

  async execute(userId: string): Promise<UserDevice[]> {
    if (!(await this.accounts.findById(userId))) {
      throw new AppUserNotFoundError();
    }
    return this.devices.listForUser(userId);
  }
}

/**
 * Frees the account for another phone (ADR-0007): the current device is released and its
 * sessions end at once. The next login binds the new phone.
 */
@Injectable()
export class ReleaseUserDeviceUseCase {
  constructor(
    private readonly accounts: AppAccountRepository,
    private readonly unitOfWork: AppAuthUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(actor: CmsPrincipal, userId: string): Promise<void> {
    if (!(await this.accounts.findById(userId))) {
      throw new AppUserNotFoundError();
    }

    await this.unitOfWork.run(async (tx) => {
      await tx.userLock.lock(userId);
      const device = await tx.devices.findActiveForUser(userId);
      if (!device) throw new NoActiveDeviceError();

      const now = this.clock.now();
      await tx.devices.release(device.id, now, actor.id);
      await tx.refreshTokens.revokeAllForDevice(device.id, now);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.release`,
        entityType: ENTITY,
        entityId: device.id,
        before: userDeviceSnapshot(device),
      });
    });
  }
}
