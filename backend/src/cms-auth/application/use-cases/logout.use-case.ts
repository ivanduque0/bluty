import { Injectable } from '@nestjs/common';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  parseRefreshToken,
  refreshSecretMatches,
} from '../../domain/refresh-token.js';
import { RefreshTokenRepository } from '../ports/refresh-token.repository.js';

/** Revokes a refresh token. Never fails, so it doesn't reveal whether a token exists. */
@Injectable()
export class LogoutUseCase {
  constructor(
    private readonly refreshTokens: RefreshTokenRepository,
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
