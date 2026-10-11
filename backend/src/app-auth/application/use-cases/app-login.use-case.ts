import { Injectable } from '@nestjs/common';
import { InvalidPhoneError } from '../../../memberships/domain/membership-errors.js';
import { normalizePhone } from '../../../shared/domain/phone.js';
import {
  DeviceMismatchError,
  NotRegisteredError,
} from '../../domain/app-auth-errors.js';
import type { DevicePlatform } from '../../domain/user-device.js';
import { AppAccountRepository } from '../ports/app-account.repository.js';
import { AppAuthUnitOfWork } from '../ports/app-auth-unit-of-work.js';
import {
  AppSessionIssuer,
  type AppSessionTokens,
} from '../app-session-issuer.js';

export interface AppLoginCommand {
  phone: string;
  deviceIdentifier: string;
  deviceName: string | null;
  platform: DevicePlatform;
}

/**
 * Phone number + device login (ADR-0007). The first login binds the phone; later logins
 * only succeed from it until a CMS user releases it. Suspended members can log in: the app
 * tells them they are suspended when they try to open.
 */
@Injectable()
export class AppLoginUseCase {
  constructor(
    private readonly accounts: AppAccountRepository,
    private readonly unitOfWork: AppAuthUnitOfWork,
    private readonly sessions: AppSessionIssuer,
  ) {}

  async execute(command: AppLoginCommand): Promise<AppSessionTokens> {
    const phone = normalizePhone(command.phone);
    if (!phone) throw new InvalidPhoneError(command.phone);

    const user = await this.accounts.findByPhone(phone);
    if (!user || (await this.accounts.listMemberships(user.id)).length === 0) {
      throw new NotRegisteredError();
    }

    return this.unitOfWork.run(async (tx) => {
      await tx.userLock.lock(user.id);
      let device = await tx.devices.findActiveForUser(user.id);
      if (!device) {
        device = await tx.devices.bind({
          userId: user.id,
          deviceIdentifier: command.deviceIdentifier,
          deviceName: command.deviceName,
          platform: command.platform,
        });
      } else if (device.deviceIdentifier !== command.deviceIdentifier) {
        throw new DeviceMismatchError();
      }

      return this.sessions.start(
        { userId: user.id, deviceId: device.id },
        tx.refreshTokens,
      );
    });
  }
}
