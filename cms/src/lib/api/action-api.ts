import 'server-only';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { routing } from '@/i18n/routing';
import { refreshSession } from '@/lib/session/refresh-session';
import {
  ACCESS_COOKIE,
  REFRESH_COOKIE,
  clearSession,
  writeSession,
} from '@/lib/session/session-cookies';
import { apiWithToken, type Api } from './server-api';

/**
 * API client for Server Actions. The proxy doesn't renew sessions for actions, so this
 * does it when the access cookie has expired: unlike pages, actions may write cookies.
 * Returns null when there is no session left (the action should send the user to login).
 */
export async function actionApi(): Promise<Api | null> {
  const store = await cookies();
  const access = store.get(ACCESS_COOKIE)?.value;
  if (access) return apiWithToken(access);

  const refresh = store.get(REFRESH_COOKIE)?.value;
  const tokens = refresh ? await refreshSession(refresh) : null;
  if (!tokens) return null;
  writeSession(store, tokens);
  return apiWithToken(tokens.accessToken);
}

/**
 * For actions whose session is gone (no cookies left, or the API answered 401): clears the
 * cookies and sends the user to the login page in their language.
 */
export async function endSession(locale: string): Promise<never> {
  clearSession(await cookies());
  redirect(locale === routing.defaultLocale ? '/login' : `/${locale}/login`);
}
