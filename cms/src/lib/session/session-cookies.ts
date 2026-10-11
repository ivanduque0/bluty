/**
 * The CMS session lives in two httpOnly cookies, so browser JavaScript never sees the
 * tokens (BFF pattern): only the Next.js server reads them and calls the API.
 */
export const ACCESS_COOKIE = 'bluty_access';
export const REFRESH_COOKIE = 'bluty_refresh';

/** Renew a bit before the API rejects the token, so a request never races its expiry. */
const ACCESS_EARLY_EXPIRY_SECONDS = 30;
/** Matches the API's CMS_REFRESH_TOKEN_TTL_DAYS default; if shorter, refresh just fails. */
const REFRESH_MAX_AGE_SECONDS = 30 * 24 * 60 * 60;

export interface SessionTokens {
  accessToken: string;
  /** Seconds until the access token expires. */
  expiresIn: number;
  refreshToken: string;
}

interface CookieWriter {
  set(
    name: string,
    value: string,
    options: {
      httpOnly: boolean;
      secure: boolean;
      sameSite: 'lax';
      path: string;
      maxAge: number;
    },
  ): unknown;
}

const secure = () =>
  (process.env.SESSION_COOKIE_SECURE ??
    String(process.env.NODE_ENV === 'production')) === 'true';

const options = (maxAge: number) => ({
  httpOnly: true,
  secure: secure(),
  sameSite: 'lax' as const,
  path: '/',
  maxAge,
});

/** Works with cookies() in Server Actions and with NextResponse cookies in the proxy. */
export function writeSession(
  cookies: CookieWriter,
  tokens: SessionTokens,
): void {
  cookies.set(
    ACCESS_COOKIE,
    tokens.accessToken,
    options(Math.max(tokens.expiresIn - ACCESS_EARLY_EXPIRY_SECONDS, 1)),
  );
  cookies.set(
    REFRESH_COOKIE,
    tokens.refreshToken,
    options(REFRESH_MAX_AGE_SECONDS),
  );
}

export function clearSession(cookies: CookieWriter): void {
  cookies.set(ACCESS_COOKIE, '', options(0));
  cookies.set(REFRESH_COOKIE, '', options(0));
}
