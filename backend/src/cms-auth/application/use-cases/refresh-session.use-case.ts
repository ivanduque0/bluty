import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  InvalidRefreshTokenError,
  RefreshTokenJustRotatedError,
} from '../../domain/cms-auth-errors.js';
import {
  parseRefreshToken,
  refreshSecretMatches,
  refreshTokenStatus,
} from '../../domain/refresh-token.js';
import { CmsAccountRepository } from '../ports/cms-account.repository.js';
import { RefreshTokenUnitOfWork } from '../ports/refresh-token-unit-of-work.js';
import { RefreshTokenRepository } from '../ports/refresh-token.repository.js';
import { SessionIssuer, type CmsSessionTokens } from '../session-issuer.js';

/**
 * Rotates a refresh token: the presented one is revoked and a new session is issued.
 * Presenting a token that was already rotated means it was copied (likely stolen), so
 * every session of that user is revoked, unless it was rotated seconds ago: then two
 * requests of the same browser raced to renew, and the loser is told so without ending
 * anything. A token ended otherwise (logout, password change) is just refused.
 */
@Injectable()
export class RefreshSessionUseCase {
  constructor(
    private readonly accounts: CmsAccountRepository,
    private readonly refreshTokens: RefreshTokenRepository,
    private readonly unitOfWork: RefreshTokenUnitOfWork,
    private readonly sessions: SessionIssuer,
    private readonly clock: Clock,
  ) {}

  async execute(presentedToken: string): Promise<CmsSessionTokens> {
    const parsed = parseRefreshToken(presentedToken);
    if (!parsed) throw new InvalidRefreshTokenError();

    const stored = await this.refreshTokens.findById(parsed.id);
    if (!stored || !refreshSecretMatches(parsed.secret, stored.tokenHash)) {
      throw new InvalidRefreshTokenError();
    }

    const now = this.clock.now();
    const status = refreshTokenStatus(stored, now);
    if (status === 'just_rotated') throw new RefreshTokenJustRotatedError();
    if (status === 'reused') {
      await this.refreshTokens.revokeAllForUser(stored.cmsUserId, now);
      throw new InvalidRefreshTokenError();
    }
    if (status === 'revoked' || status === 'expired') {
      throw new InvalidRefreshTokenError();
    }

    const account = await this.accounts.findActiveById(stored.cmsUserId);
    if (!account) throw new InvalidRefreshTokenError();

    return this.unitOfWork.run(async (refreshTokens) => {
      const replacementId = randomUUID();
      // If a concurrent request already rotated this token, only one of them wins.
      const rotated = await refreshTokens.revokeIfActive(
        stored.id,
        now,
        replacementId,
      );
      if (!rotated) throw new RefreshTokenJustRotatedError();

      return this.sessions.start(account, refreshTokens, replacementId);
    });
  }
}
