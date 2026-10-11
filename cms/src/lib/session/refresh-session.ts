import { apiUrl } from '@/lib/api/config';
import type { SessionTokens } from './session-cookies';

/**
 * Exchanges the refresh token for a new session (the API rotates it). Returns null when the
 * session can't be renewed (expired, revoked or reused): the user must log in again.
 */
export async function refreshSession(
  refreshToken: string,
): Promise<SessionTokens | null> {
  try {
    const response = await fetch(`${apiUrl()}/cms/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken }),
      cache: 'no-store',
    });
    return response.ok ? ((await response.json()) as SessionTokens) : null;
  } catch {
    return null;
  }
}
