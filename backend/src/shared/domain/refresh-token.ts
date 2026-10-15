import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';

/**
 * Refresh tokens are opaque strings "<id>.<secret>". The id locates the stored record;
 * only a SHA-256 hash of the secret is stored, so a database leak doesn't expose usable
 * tokens. SHA-256 (not Argon2) is enough: the secret is 256 random bits, not a password.
 *
 * Shared by CMS and app sessions; each keeps its own table and token record.
 */

export interface ParsedRefreshToken {
  id: string;
  secret: string;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const SECRET = /^[A-Za-z0-9_-]{43}$/; // 32 bytes in base64url

export function generateRefreshSecret(): string {
  return randomBytes(32).toString('base64url');
}

export function hashRefreshSecret(secret: string): string {
  return createHash('sha256').update(secret).digest('hex');
}

export function formatRefreshToken(id: string, secret: string): string {
  return `${id}.${secret}`;
}

export function parseRefreshToken(token: unknown): ParsedRefreshToken | null {
  if (typeof token !== 'string') return null;
  const [id, secret, ...rest] = token.split('.');
  if (rest.length > 0 || !UUID.test(id ?? '') || !SECRET.test(secret ?? '')) {
    return null;
  }
  return { id, secret };
}

/** Constant-time comparison of a presented secret against the stored hash. */
export function refreshSecretMatches(
  secret: string,
  storedHash: string,
): boolean {
  const presented = Buffer.from(hashRefreshSecret(secret), 'hex');
  const stored = Buffer.from(storedHash, 'hex');
  return (
    presented.length === stored.length && timingSafeEqual(presented, stored)
  );
}

export type RefreshTokenStatus =
  'active' | 'just_rotated' | 'reused' | 'revoked' | 'expired';

/**
 * How long after its rotation a token presented again counts as a race between two
 * requests of the same client (e.g. a page and a prefetch both renewing an expired access
 * token), not as a copy.
 */
export const REFRESH_REUSE_GRACE_MS = 10_000;

/**
 * - `just_rotated`: rotated less than REFRESH_REUSE_GRACE_MS ago and presented again: two
 *   requests raced to renew. Refused, but nothing is revoked: the request that won holds
 *   the new token.
 * - `reused`: rotated earlier and presented again, so it was copied, likely stolen: the
 *   caller revokes every session.
 * - `revoked`: ended without a replacement (logout, password change, account deletion,
 *   device release). Presenting it again is normal, e.g. another browser still holding it,
 *   and must not end the sessions started since.
 */
export function refreshTokenStatus(
  token: {
    revokedAt: Date | null;
    replacedById: string | null;
    expiresAt: Date;
  },
  now: Date,
): RefreshTokenStatus {
  if (token.revokedAt) {
    if (!token.replacedById) return 'revoked';
    return now.getTime() - token.revokedAt.getTime() < REFRESH_REUSE_GRACE_MS
      ? 'just_rotated'
      : 'reused';
  }
  if (token.expiresAt <= now) return 'expired';
  return 'active';
}
