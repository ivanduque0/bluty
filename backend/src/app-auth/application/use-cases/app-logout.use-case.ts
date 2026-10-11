import { Injectable } from '@nestjs/common';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  parseRefreshToken,
  refreshSecretMatches,
} from '../../../shared/domain/refresh-token.js';
import { AppRefreshTokenRepository } from '../ports/app-refresh-token.repository.js';

/**
 * Revokes a refresh token. Never fails, so it doesn't reveal whether a token exists. The
 * device stays bound: logging out doesn't free the account for another phone.
 */
@Injectable()
export class AppLogoutUseCase {
  constructor(
    private readonly refreshTokens: AppRefreshTokenRepository,
    private readonly clock: Clock,
  ) {}

  async execute(presentedToken: string): Promise<void> {
    const parsed = parseRefreshToken(presentedToken);
    if (!parsed) return;

    const stored = await this.refreshTokens.findById(parsed.id);
    if (!stored || !refreshSecretMatches(parsed.secret, stored.tokenHash)) {
      return;
    }
    await this.refreshTokens.revokeIfActive(stored.id, this.clock.now());
  }
}
