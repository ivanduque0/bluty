export * from '../../shared/domain/refresh-token.js';

/** A stored CMS refresh token. Format, hashing and status rules: shared/domain/refresh-token. */
export interface RefreshToken {
  id: string;
  cmsUserId: string;
  tokenHash: string;
  expiresAt: Date;
  /** Set when rotated, used for logout, or revoked after reuse detection. */
  revokedAt: Date | null;
  replacedById: string | null;
}
