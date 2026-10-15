'use server';

import { routing } from '@/i18n/routing';
import { cookies, headers } from 'next/headers';
import { redirect } from 'next/navigation';
import { z } from 'zod';
import { clientIpHeaders } from '@/lib/api/client-ip';
import { apiUrl } from '@/lib/api/config';
import {
  REFRESH_COOKIE,
  clearSession,
  writeSession,
  type SessionTokens,
} from '@/lib/session/session-cookies';

export type LoginState =
  | { error?: undefined }
  | { error: 'invalid_credentials' | 'too_many_attempts' | 'unavailable' };

const loginSchema = z.object({
  email: z.string().trim().min(1),
  password: z.string().min(1),
  // Only same-site paths, so the login page can't be used to redirect elsewhere.
  next: z
    .string()
    .regex(/^\/(?!\/)/)
    .optional()
    .catch(undefined),
  locale: z.string().optional(),
});

/** Logs in through the API and keeps the tokens in httpOnly cookies. */
export async function login(
  _previous: LoginState,
  form: FormData,
): Promise<LoginState> {
  const parsed = loginSchema.safeParse(Object.fromEntries(form));
  if (!parsed.success) return { error: 'invalid_credentials' };
  const { email, password, next, locale } = parsed.data;

  let response: Response;
  try {
    response = await fetch(`${apiUrl()}/cms/auth/login`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        // Login is limited per browser too: say which one this is.
        ...clientIpHeaders((await headers()).get('x-forwarded-for')),
      },
      body: JSON.stringify({ email, password }),
      cache: 'no-store',
    });
  } catch {
    return { error: 'unavailable' };
  }
  if (response.status === 429) return { error: 'too_many_attempts' };
  if (!response.ok) {
    return {
      error: response.status === 401 ? 'invalid_credentials' : 'unavailable',
    };
  }

  writeSession(await cookies(), (await response.json()) as SessionTokens);
  const prefix = locale && locale !== routing.defaultLocale ? `/${locale}` : '';
  redirect(`${prefix}${next ?? '/'}`);
}

/** Revokes the refresh token on the API and clears the session cookies. */
export async function logout(form: FormData): Promise<void> {
  const store = await cookies();
  const refreshToken = store.get(REFRESH_COOKIE)?.value;
  if (refreshToken) {
    await fetch(`${apiUrl()}/cms/auth/logout`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken }),
      cache: 'no-store',
    }).catch(() => undefined);
  }
  clearSession(store);
  const locale = form.get('locale');
  redirect(
    locale && locale !== routing.defaultLocale
      ? `/${String(locale)}/login`
      : '/login',
  );
}
