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

/**
 * When another request of the same browser renewed the session a moment ago, its response
 * is about to set the new cookies: wait a little before loading the page again with them.
 */
const RACE_RETRY_DELAY_MS = 300;
/** Reloads after a lost race before giving up, so the browser never loops. */
const MAX_RACE_RETRIES = 2;
const RACE_RETRIES_COOKIE = 'bluty_renew_retries';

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
 * to the same URL with them, once every 15 minutes at most. When two requests renew at
 * once (e.g. a page and a prefetch), the one that loses the race keeps the cookies and
 * loads the page again, now with those the winner set. Server Actions (POSTs with a
 * Next-Action header) are left alone: they renew the session themselves (see action-api).
 */
export async function proxy(request: NextRequest) {
  if (request.headers.has('next-action')) return intl(request);

  const { pathname } = request.nextUrl;
  const prefix = localePrefix(pathname);
  const onLogin = withoutLocale(pathname).startsWith('/login');
  const access = request.cookies.get(ACCESS_COOKIE)?.value;
  const refresh = request.cookies.get(REFRESH_COOKIE)?.value;

  if (!access && refresh) {
    const result = await refreshSession(
      refresh,
      request.headers.get('x-forwarded-for'),
    );
    // From nextUrl, not by joining strings: a path like "//other.site" stays on this site.
    const samePage = request.nextUrl.clone();
    const retries =
      Number(request.cookies.get(RACE_RETRIES_COOKIE)?.value) || 0;
    if (result.status === 'raced' && retries < MAX_RACE_RETRIES) {
      await new Promise((resolve) => setTimeout(resolve, RACE_RETRY_DELAY_MS));
      const response = NextResponse.redirect(samePage);
      response.cookies.set(RACE_RETRIES_COOKIE, String(retries + 1), {
        httpOnly: true,
        sameSite: 'lax',
        path: '/',
        maxAge: 15,
      });
      return response;
    }
    switch (result.status) {
      case 'renewed': {
        const response = NextResponse.redirect(samePage);
        writeSession(response.cookies, result.tokens);
        response.cookies.delete(RACE_RETRIES_COOKIE);
        return response;
      }
      // Two lost races in a row: the winner's cookies never came, so start over.
      case 'raced':
      case 'ended': {
        const response = NextResponse.redirect(loginUrl(request, prefix));
        clearSession(response.cookies);
        return response;
      }
    }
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
