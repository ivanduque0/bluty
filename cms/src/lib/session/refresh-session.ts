import { clientIpHeaders } from '@/lib/api/client-ip';
import { apiUrl } from '@/lib/api/config';
import type { SessionTokens } from './session-cookies';

/**
 * Exchanges the refresh token for a new session (the API rotates it). Returns null when the
 * session can't be renewed (expired, revoked or reused): the user must log in again.
 */
export async function refreshSession(
  refreshToken: string,
  /** The request's X-Forwarded-For, to pass the browser's IP on (see client-ip). */
  forwardedFor: string | null,
): Promise<SessionTokens | null> {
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
    return response.ok ? ((await response.json()) as SessionTokens) : null;
  } catch {
    return null;
  }
}
