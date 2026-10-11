import { NextResponse, type NextRequest } from 'next/server';
import { clearSession } from '@/lib/session/session-cookies';

/**
 * Ends a session the API no longer accepts (e.g. the account was deleted). Pages can't
 * delete cookies, so they redirect here; without this, the stale access cookie would send
 * the user from /login straight back to the panel.
 */
export function GET(request: NextRequest) {
  const response = NextResponse.redirect(new URL('/login', request.url));
  clearSession(response.cookies);
  return response;
}
