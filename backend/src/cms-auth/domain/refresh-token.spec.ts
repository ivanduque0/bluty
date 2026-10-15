import {
  REFRESH_REUSE_GRACE_MS,
  formatRefreshToken,
  generateRefreshSecret,
  hashRefreshSecret,
  parseRefreshToken,
  refreshSecretMatches,
  refreshTokenStatus,
} from './refresh-token.js';

const ID = '3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70';

describe('refresh tokens', () => {
  it('generates 256-bit base64url secrets that are unique', () => {
    const a = generateRefreshSecret();
    const b = generateRefreshSecret();

    expect(a).toMatch(/^[A-Za-z0-9_-]{43}$/);
    expect(a).not.toBe(b);
  });

  it('round-trips format and parse', () => {
    const secret = generateRefreshSecret();

    expect(parseRefreshToken(formatRefreshToken(ID, secret))).toEqual({
      id: ID,
      secret,
    });
  });

  it.each([
    undefined,
    null,
    42,
    '',
    'not-a-token',
    `${ID}`,
    `${ID}.`,
    `not-a-uuid.${'a'.repeat(43)}`,
    `${ID}.${'a'.repeat(42)}`,
    `${ID}.${'a'.repeat(43)}.extra`,
    `${ID}.${'+'.repeat(43)}`,
  ])('rejects malformed token %o', (token) => {
    expect(parseRefreshToken(token)).toBeNull();
  });

  it('stores a SHA-256 hash, never the secret itself', () => {
    const secret = generateRefreshSecret();
    const hash = hashRefreshSecret(secret);

    expect(hash).toMatch(/^[0-9a-f]{64}$/);
    expect(hash).not.toContain(secret);
  });

  it('matches only the secret that produced the hash', () => {
    const secret = generateRefreshSecret();
    const hash = hashRefreshSecret(secret);

    expect(refreshSecretMatches(secret, hash)).toBe(true);
    expect(refreshSecretMatches(generateRefreshSecret(), hash)).toBe(false);
    expect(refreshSecretMatches(secret, 'abcd')).toBe(false);
  });
});

describe('refreshTokenStatus', () => {
  const now = new Date('2026-10-08T12:00:00Z');
  const token = {
    id: ID,
    cmsUserId: 'user-1',
    tokenHash: 'hash',
    expiresAt: new Date('2026-11-08T12:00:00Z'),
    revokedAt: null,
    replacedById: null,
  };

  it('is active before expiry and not revoked', () => {
    expect(refreshTokenStatus(token, now)).toBe('active');
  });

  it('is expired from the expiry instant onwards', () => {
    expect(refreshTokenStatus({ ...token, expiresAt: now }, now)).toBe(
      'expired',
    );
  });

  it('was just rotated within seconds of its rotation: a race, not a copy', () => {
    const rotated = { ...token, replacedById: 'newer-token' };
    const at = (ms: number) => new Date(now.getTime() - ms);

    expect(refreshTokenStatus({ ...rotated, revokedAt: now }, now)).toBe(
      'just_rotated',
    );
    expect(
      refreshTokenStatus(
        { ...rotated, revokedAt: at(REFRESH_REUSE_GRACE_MS - 1) },
        now,
      ),
    ).toBe('just_rotated');
    expect(
      refreshTokenStatus(
        { ...rotated, revokedAt: at(REFRESH_REUSE_GRACE_MS) },
        now,
      ),
    ).toBe('reused');
  });

  it('is reused when it was already rotated, even if also expired', () => {
    expect(
      refreshTokenStatus(
        {
          ...token,
          revokedAt: new Date(now.getTime() - REFRESH_REUSE_GRACE_MS),
          replacedById: 'newer-token',
          expiresAt: new Date(0),
        },
        now,
      ),
    ).toBe('reused');
  });

  it('is only revoked when it ended without a replacement (logout, password change)', () => {
    expect(refreshTokenStatus({ ...token, revokedAt: now }, now)).toBe(
      'revoked',
    );
  });
});
