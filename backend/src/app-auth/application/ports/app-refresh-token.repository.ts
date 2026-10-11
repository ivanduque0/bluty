import type { AppRefreshToken } from '../../domain/app-refresh-token.js';

export interface NewAppRefreshToken {
  id: string;
  userDeviceId: string;
  tokenHash: string;
  expiresAt: Date;
}

export abstract class AppRefreshTokenRepository {
  abstract findById(id: string): Promise<AppRefreshToken | null>;
  abstract create(token: NewAppRefreshToken): Promise<void>;
  /**
   * Revokes the token only if it is still active. Returns false if it was already revoked,
   * which makes concurrent rotations of the same token safe: only one of them wins.
   */
  abstract revokeIfActive(
    id: string,
    at: Date,
    replacedById?: string,
  ): Promise<boolean>;
  /** Ends every session of a device: on reuse detection and when the device is released. */
  abstract revokeAllForDevice(userDeviceId: string, at: Date): Promise<void>;
}
