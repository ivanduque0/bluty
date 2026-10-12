import type { ThrottlerGetTrackerFunction } from '@nestjs/throttler';
import { normalizeEmail } from '../../shared/domain/email.js';
import { parseRefreshToken } from '../../shared/domain/refresh-token.js';
import type { CmsPrincipal } from '../application/ports/access-token-issuer.js';

/**
 * What CMS rate limits count by. The CMS calls the API from its own server (BFF), so every
 * admin arrives from the same IP: counting per IP would make one person's typos lock
 * everyone out, and enough admins renewing sessions at once would log them all out.
 * So each endpoint has two limits:
 * - per account or session (5/min), so one person's mistakes don't block the others;
 * - per browser IP (20/min), so trying one password on many accounts is still limited.
 *   The browser's IP comes from the CMS (see clientIp); without it, the connection's.
 */

type Request = {
  ip?: string;
  /** Set by clientIpMiddleware. */
  clientIp?: string;
  body?: { email?: unknown; refreshToken?: unknown };
  cmsPrincipal?: CmsPrincipal;
};

const byIp = (request: Request) => `ip:${request.clientIp ?? request.ip ?? ''}`;

/** Per browser IP: the ceiling for all attempts from one place, whatever the account. */
export const byClientIp: ThrottlerGetTrackerFunction = (request: Request) =>
  byIp(request);

/** Login: per email tried, so guessing one account's password doesn't block the others. */
export const byLoginEmail: ThrottlerGetTrackerFunction = (request: Request) => {
  const email = request.body?.email;
  return typeof email === 'string' && email.trim()
    ? `cms-login:${normalizeEmail(email)}`
    : byIp(request);
};

/** Refresh: per session (the refresh token's id, never its secret). */
export const byRefreshSession: ThrottlerGetTrackerFunction = (
  request: Request,
) => {
  const parsed = parseRefreshToken(request.body?.refreshToken);
  return parsed ? `cms-refresh:${parsed.id}` : byIp(request);
};

/** Endpoints behind CmsJwtGuard (e.g. changing your password): per logged-in user. */
export const byCmsUser: ThrottlerGetTrackerFunction = (request: Request) =>
  request.cmsPrincipal ? `cms-user:${request.cmsPrincipal.id}` : byIp(request);

const MINUTE = 60_000;

/** 5 attempts per minute per account (counted with `getTracker`), 20 per browser IP. */
export const perMinute = (getTracker: ThrottlerGetTrackerFunction) => ({
  default: { limit: 5, ttl: MINUTE, getTracker },
  clientIp: { limit: 20, ttl: MINUTE, getTracker: byClientIp },
});
