import { clientIpHeaders } from '@/lib/api/client-ip';
import { apiUrl } from '@/lib/api/config';
import type { SessionTokens } from './session-cookies';

/**
 * - renewed: a new session (the API rotated the refresh token).
 * - raced: another request of the same browser renewed it a moment ago and holds the new
 *   cookies; this one must not touch them.
 * - ended: expired, revoked or reused, or the API is unreachable: log in again.
 */
export type RefreshResult =
  | { status: 'renewed'; tokens: SessionTokens }
  | { status: 'raced' }
  | { status: 'ended' };

/** Exchanges the refresh token for a new session. */
export async function refreshSession(
  refreshToken: string,
  /** The request's X-Forwarded-For, to pass the browser's IP on (see client-ip). */
  forwardedFor: string | null,
): Promise<RefreshResult> {
  try {
    const response = await fetch(`${apiUrl()}/cms/auth/refresh`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        ...clientIpHeaders(forwardedFor),
      },
      body: JSON.stringify({ refreshToken }),
      cache: 'no-store',
    });
    if (response.ok) {
      return {
        status: 'renewed',
        tokens: (await response.json()) as SessionTokens,
      };
    }
    const { code } = (await response.json().catch(() => ({}))) as {
      code?: string;
    };
    return code === 'REFRESH_TOKEN_JUST_ROTATED'
      ? { status: 'raced' }
      : { status: 'ended' };
  } catch {
    return { status: 'ended' };
  }
}
