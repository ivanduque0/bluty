import type { CmsRole } from '../../domain/cms-role.js';

/** Identity carried by a CMS access token. */
export interface CmsPrincipal {
  id: string;
  role: CmsRole;
}

export interface IssuedAccessToken {
  token: string;
  /** Seconds until expiry. */
  expiresIn: number;
}

/** Issues and verifies short-lived CMS access tokens. */
export abstract class AccessTokenIssuer {
  abstract issue(principal: CmsPrincipal): Promise<IssuedAccessToken>;
  /** Returns null for invalid, expired or foreign (e.g. mobile app) tokens. */
  abstract verify(token: string): Promise<CmsPrincipal | null>;
}
