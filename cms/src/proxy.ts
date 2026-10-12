import createIntlMiddleware from 'next-intl/middleware';
import { NextResponse, type NextRequest } from 'next/server';
import { routing } from './i18n/routing';
import { refreshSession } from './lib/session/refresh-session';
import {
  ACCESS_COOKIE,
  REFRESH_COOKIE,
  clearSession,
  writeSession,
} from './lib/session/session-cookies';

const intl = createIntlMiddleware(routing);

/** Path without the locale prefix: "/en/contracts" → "/contracts". */
function withoutLocale(pathname: string): string {
  const [, first, ...rest] = pathname.split('/');
  return (routing.locales as readonly string[]).includes(first ?? '')
    ? `/${rest.join('/')}`
    : pathname;
}

function localePrefix(pathname: string): string {
  const first = pathname.split('/')[1] ?? '';
  return first !== routing.defaultLocale &&
    (routing.locales as readonly string[]).includes(first)
    ? `/${first}`
    : '';
}

/**
 * Runs before every page: renews the session and keeps logged-out users on the login page.
 *
 * The access cookie expires with its token, so a missing one means "renew". Pages can't
 * write cookies, so it happens here: the new cookies are set and the browser is sent back
 * to the same URL with them, once every 15 minutes at most. Server Actions (POSTs with a
 * Next-Action header) are left alone: they renew the session themselves (see action-api).
 */
export async function proxy(request: NextRequest) {
  if (request.headers.has('next-action')) return intl(request);

  const { pathname, search } = request.nextUrl;
  const prefix = localePrefix(pathname);
  const onLogin = withoutLocale(pathname).startsWith('/login');
  const access = request.cookies.get(ACCESS_COOKIE)?.value;
  const refresh = request.cookies.get(REFRESH_COOKIE)?.value;

  if (!access && refresh) {
    const tokens = await refreshSession(
      refresh,
      request.headers.get('x-forwarded-for'),
    );
    const target = tokens
      ? new URL(`${pathname}${search}`, request.url)
      : loginUrl(request, prefix);
    const response = NextResponse.redirect(target);
    if (tokens) writeSession(response.cookies, tokens);
    else clearSession(response.cookies);
    return response;
  }

  if (!access && !onLogin)
    return NextResponse.redirect(loginUrl(request, prefix));
  if (access && onLogin)
    return NextResponse.redirect(new URL(`${prefix}/`, request.url));

  return intl(request);
}

function loginUrl(request: NextRequest, prefix: string): URL {
  const url = new URL(`${prefix}/login`, request.url);
  const { pathname, search } = request.nextUrl;
  const back = withoutLocale(pathname);
  if (back !== '/' && !back.startsWith('/login')) {
    url.searchParams.set('next', `${back}${search}`);
  }
  return url;
}

export const config = {
  // Everything except Next.js internals and files with an extension (icons, images…).
  matcher: '/((?!api|_next|_vercel|.*\\..*).*)',
};
