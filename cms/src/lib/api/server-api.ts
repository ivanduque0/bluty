import 'server-only';
import createClient from 'openapi-fetch';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { connection } from 'next/server';
import { apiUrl } from './config';
import { ApiError } from './errors';
import type { paths } from './schema';
import { ACCESS_COOKIE } from '@/lib/session/session-cookies';

export type Api = ReturnType<typeof createClient<paths>>;

export function apiWithToken(
  accessToken: string | undefined,
  /** Extra headers for every call, e.g. the browser's IP (see client-ip). */
  extraHeaders: Record<string, string> = {},
): Api {
  return createClient<paths>({
    baseUrl: apiUrl(),
    headers: {
      ...extraHeaders,
      ...(accessToken && { Authorization: `Bearer ${accessToken}` }),
    },
    // Every CMS screen shows live data for the logged-in user.
    cache: 'no-store',
  });
}

/**
 * API client for Server Components. The proxy has already renewed the session, so the
 * access cookie is present. Callers sit behind a <Suspense> boundary and await this first:
 * everything after it runs only for a real request, never while Next.js prerenders (not
 * even the runtime prefetch, where cookies are available but fetch and the current time,
 * used by next-intl's getTranslations, are not).
 */
export async function serverApi(): Promise<Api> {
  await connection();
  return apiWithToken((await cookies()).get(ACCESS_COOKIE)?.value);
}

/** Clears the session cookies and shows the login page (see app/api/session/end). */
export const END_SESSION_PATH = '/api/session/end';

/**
 * Returns the data of a successful call. A 401 means the session ended on the API side
 * (e.g. the account was deleted), so the session is cleared and the user logs in again.
 */
export function unwrap<T>(result: {
  data?: T;
  error?: unknown;
  response: Response;
}): T {
  if (result.response.status === 401) redirect(END_SESSION_PATH);
  if (result.error !== undefined || !result.response.ok) {
    throw ApiError.from(result.response.status, result.error);
  }
  return result.data as T;
}
