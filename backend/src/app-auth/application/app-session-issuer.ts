import { randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { Clock } from '../../shared/application/ports/clock.js';
import {
  formatRefreshToken,
  generateRefreshSecret,
  hashRefreshSecret,
} from '../../shared/domain/refresh-token.js';
import {
  AppAccessTokenIssuer,
  type AppPrincipal,
} from './ports/app-access-token-issuer.js';
import type { AppRefreshTokenRepository } from './ports/app-refresh-token.repository.js';
import {
  APP_SESSION_SETTINGS,
  type AppSessionSettings,
} from './ports/app-session-settings.js';

const DAY_MS = 24 * 60 * 60 * 1000;

export interface AppSessionTokens {
  accessToken: string;
  /** Seconds until the access token expires. */
  expiresIn: number;
  refreshToken: string;
}

/**
 * Issues an access token plus a new refresh token for a device. Shared by login and
 * refresh: every refresh starts a full expiry window again, so the session slides with use.
 */
@Injectable()
export class AppSessionIssuer {
  constructor(
    private readonly accessTokens: AppAccessTokenIssuer,
    private readonly clock: Clock,
    @Inject(APP_SESSION_SETTINGS)
    private readonly settings: AppSessionSettings,
  ) {}

  async start(
    principal: AppPrincipal,
    refreshTokens: AppRefreshTokenRepository,
    refreshTokenId: string = randomUUID(),
  ): Promise<AppSessionTokens> {
    const access = await this.accessTokens.issue(principal);

    const secret = generateRefreshSecret();
    await refreshTokens.create({
      id: refreshTokenId,
      userDeviceId: principal.deviceId,
      tokenHash: hashRefreshSecret(secret),
      expiresAt: new Date(
        this.clock.now().getTime() + this.settings.refreshTokenTtlDays * DAY_MS,
      ),
    });

    return {
      accessToken: access.token,
      expiresIn: access.expiresIn,
      refreshToken: formatRefreshToken(refreshTokenId, secret),
    };
  }
}
