import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  parseRefreshToken,
  refreshSecretMatches,
  refreshTokenStatus,
} from '../../../shared/domain/refresh-token.js';
import {
  DeviceMismatchError,
  InvalidAppRefreshTokenError,
  NotRegisteredError,
} from '../../domain/app-auth-errors.js';
import { AppAccountRepository } from '../ports/app-account.repository.js';
import { AppAuthUnitOfWork } from '../ports/app-auth-unit-of-work.js';
import { AppRefreshTokenRepository } from '../ports/app-refresh-token.repository.js';
import { UserDeviceRepository } from '../ports/user-device.repository.js';
import {
  AppSessionIssuer,
  type AppSessionTokens,
} from '../app-session-issuer.js';

/**
 * Rotates a refresh token, starting a new expiry window. The app also sends its device
 * identifier: a stolen token is useless without it. Reusing a rotated token ends every
 * session of that device.
 */
@Injectable()
export class RefreshAppSessionUseCase {
  constructor(
    private readonly accounts: AppAccountRepository,
    private readonly devices: UserDeviceRepository,
    private readonly refreshTokens: AppRefreshTokenRepository,
    private readonly unitOfWork: AppAuthUnitOfWork,
    private readonly sessions: AppSessionIssuer,
    private readonly clock: Clock,
  ) {}

  async execute(
    presentedToken: string,
    deviceIdentifier: string,
  ): Promise<AppSessionTokens> {
    const parsed = parseRefreshToken(presentedToken);
    if (!parsed) throw new InvalidAppRefreshTokenError();

    const stored = await this.refreshTokens.findById(parsed.id);
    if (!stored || !refreshSecretMatches(parsed.secret, stored.tokenHash)) {
      throw new InvalidAppRefreshTokenError();
    }

    const now = this.clock.now();
    const status = refreshTokenStatus(stored, now);
    // A race between two renewals: refused, but the session that won is kept.
    if (status === 'just_rotated') throw new InvalidAppRefreshTokenError();
    if (status === 'reused') {
      await this.refreshTokens.revokeAllForDevice(stored.userDeviceId, now);
      throw new InvalidAppRefreshTokenError();
    }
    if (status === 'revoked' || status === 'expired') {
      throw new InvalidAppRefreshTokenError();
    }

    // Released devices have their tokens revoked, so this only guards against races.
    const device = await this.devices.findById(stored.userDeviceId);
    if (!device || device.releasedAt) throw new InvalidAppRefreshTokenError();
    if (device.deviceIdentifier !== deviceIdentifier) {
      throw new DeviceMismatchError();
    }
    if ((await this.accounts.listMemberships(device.userId)).length === 0) {
      throw new NotRegisteredError();
    }

    return this.unitOfWork.run(async (tx) => {
      const replacementId = randomUUID();
      // If a concurrent request already rotated this token, only one of them wins.
      const rotated = await tx.refreshTokens.revokeIfActive(
        stored.id,
        now,
        replacementId,
      );
      if (!rotated) throw new InvalidAppRefreshTokenError();

      return this.sessions.start(
        { userId: device.userId, deviceId: device.id },
        tx.refreshTokens,
        replacementId,
      );
    });
  }
}
