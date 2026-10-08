import type { RefreshTokenRepository } from './refresh-token.repository.js';

/** Runs work atomically with a refresh token repository bound to one transaction. */
export abstract class RefreshTokenUnitOfWork {
  abstract run<T>(
    work: (refreshTokens: RefreshTokenRepository) => Promise<T>,
  ): Promise<T>;
}
