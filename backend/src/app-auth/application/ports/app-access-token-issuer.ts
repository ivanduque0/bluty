/** Identity carried by an app access token: the user and the device the session belongs to. */
export interface AppPrincipal {
  userId: string;
  deviceId: string;
}

export interface IssuedAppAccessToken {
  token: string;
  /** Seconds until expiry. */
  expiresIn: number;
}

/** Issues and verifies short-lived app access tokens. */
export abstract class AppAccessTokenIssuer {
  abstract issue(principal: AppPrincipal): Promise<IssuedAppAccessToken>;
  /** Returns null for invalid, expired or foreign (e.g. CMS) tokens. */
  abstract verify(token: string): Promise<AppPrincipal | null>;
}
