import type { RefreshToken } from '../../domain/refresh-token.js';

/** Ends every session of a CMS user. Used by other features (e.g. when an account is deleted). */
export abstract class SessionRevoker {
  abstract revokeAllForUser(cmsUserId: string, at: Date): Promise<void>;
}

export interface NewRefreshToken {
  id: string;
  cmsUserId: string;
  tokenHash: string;
  expiresAt: Date;
}

export abstract class RefreshTokenRepository extends SessionRevoker {
  abstract findById(id: string): Promise<RefreshToken | null>;
  abstract create(token: NewRefreshToken): Promise<void>;
  /**
   * Revokes the token only if it is still active. Returns false if it was already revoked,
   * which makes concurrent rotations of the same token safe: only one of them wins.
   */
  abstract revokeIfActive(
    id: string,
    at: Date,
    replacedById?: string,
  ): Promise<boolean>;
}
