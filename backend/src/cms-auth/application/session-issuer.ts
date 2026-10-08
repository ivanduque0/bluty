import { randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { Clock } from '../../shared/application/ports/clock.js';
import {
  formatRefreshToken,
  generateRefreshSecret,
  hashRefreshSecret,
} from '../domain/refresh-token.js';
import {
  AccessTokenIssuer,
  type CmsPrincipal,
} from './ports/access-token-issuer.js';
import {
  CMS_SESSION_SETTINGS,
  type CmsSessionSettings,
} from './ports/cms-session-settings.js';
import type { RefreshTokenRepository } from './ports/refresh-token.repository.js';

const DAY_MS = 24 * 60 * 60 * 1000;

export interface CmsSessionTokens {
  accessToken: string;
  /** Seconds until the access token expires. */
  expiresIn: number;
  refreshToken: string;
}

/** Issues an access token plus a new refresh token. Shared by login and refresh. */
@Injectable()
export class SessionIssuer {
  constructor(
    private readonly accessTokens: AccessTokenIssuer,
    private readonly clock: Clock,
    @Inject(CMS_SESSION_SETTINGS)
    private readonly settings: CmsSessionSettings,
  ) {}

  async start(
    principal: CmsPrincipal,
    refreshTokens: RefreshTokenRepository,
    refreshTokenId: string = randomUUID(),
  ): Promise<CmsSessionTokens> {
    const access = await this.accessTokens.issue({
      id: principal.id,
      role: principal.role,
    });

    const secret = generateRefreshSecret();
    await refreshTokens.create({
      id: refreshTokenId,
      cmsUserId: principal.id,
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
