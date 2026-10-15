import 'server-only';
import { cookies, headers } from 'next/headers';
import { redirect } from 'next/navigation';
import { routing } from '@/i18n/routing';
import { refreshSession } from '@/lib/session/refresh-session';
import {
  ACCESS_COOKIE,
  REFRESH_COOKIE,
  clearSession,
  writeSession,
} from '@/lib/session/session-cookies';
import { clientIpHeaders } from './client-ip';
import { apiWithToken, type Api } from './server-api';

/**
 * API client for Server Actions. The proxy doesn't renew sessions for actions, so this
 * does it when the access cookie has expired: unlike pages, actions may write cookies.
 * Returns null when there is no session left (the action should send the user to login).
 */
export async function actionApi(): Promise<Api | null> {
  const store = await cookies();
  // Actions call rate-limited endpoints (e.g. changing your password): say who's calling.
  const forwardedFor = (await headers()).get('x-forwarded-for');
  const ipHeaders = clientIpHeaders(forwardedFor);
  const access = store.get(ACCESS_COOKIE)?.value;
  if (access) return apiWithToken(access, ipHeaders);

  const refresh = store.get(REFRESH_COOKIE)?.value;
  const result = refresh ? await refreshSession(refresh, forwardedFor) : null;
  // A race with another request also ends here: an action can't reload with the cookies
  // the winner set, and two expired requests at once from a form are rare.
  if (result?.status !== 'renewed') return null;
  writeSession(store, result.tokens);
  return apiWithToken(result.tokens.accessToken, ipHeaders);
}

/**
 * For actions whose session is gone (no cookies left, or the API answered 401): clears the
 * cookies and sends the user to the login page in their language.
 */
export async function endSession(locale: string): Promise<never> {
  clearSession(await cookies());
  redirect(locale === routing.defaultLocale ? '/login' : `/${locale}/login`);
}
