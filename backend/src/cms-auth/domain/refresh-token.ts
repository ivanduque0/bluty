import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';

/**
 * Refresh tokens are opaque strings "<id>.<secret>". The id locates the stored record;
 * only a SHA-256 hash of the secret is stored, so a database leak doesn't expose usable
 * tokens. SHA-256 (not Argon2) is enough: the secret is 256 random bits, not a password.
 */
export interface RefreshToken {
  id: string;
  cmsUserId: string;
  tokenHash: string;
  expiresAt: Date;
  /** Set when rotated, used for logout, or revoked after reuse detection. */
  revokedAt: Date | null;
  replacedById: string | null;
}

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

export type RefreshTokenStatus = 'active' | 'reused' | 'expired';

/**
 * A token that was already revoked and is presented again was copied: treat it as reuse
 * (likely theft), which revokes every session of the user.
 */
export function refreshTokenStatus(
  token: RefreshToken,
  now: Date,
): RefreshTokenStatus {
  if (token.revokedAt) return 'reused';
  if (token.expiresAt <= now) return 'expired';
  return 'active';
}
