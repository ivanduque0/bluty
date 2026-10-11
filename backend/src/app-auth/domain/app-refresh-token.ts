/** A stored app refresh token. Format, hashing and status rules: shared/domain/refresh-token. */
export interface AppRefreshToken {
  id: string;
  /** Sessions belong to a device, not just a user: releasing the device ends them. */
  userDeviceId: string;
  tokenHash: string;
  expiresAt: Date;
  /** Set when rotated, used for logout, or revoked (reuse detection, device release). */
  revokedAt: Date | null;
  replacedById: string | null;
}
