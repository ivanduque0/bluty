/** A new CMS session: a short-lived access token and a single-use refresh token. */
export class SessionTokensDto {
  /** JWT to send as `Authorization: Bearer <token>`. */
  accessToken: string;

  /**
   * Seconds until the access token expires.
   * @example 900
   */
  expiresIn: number;

  /**
   * Opaque "<id>.<secret>" token for POST /cms/auth/refresh. Rotated on every use:
   * reusing an old one revokes all sessions.
   * @example "3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.p7Qy0p3T2rN9cVhK4mZ1sXwB8uJ5aLfE6dGiOtRyHnM"
   */
  refreshToken: string;
}
