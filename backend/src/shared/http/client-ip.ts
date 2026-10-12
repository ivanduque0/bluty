import { timingSafeEqual } from 'node:crypto';
import { isIP } from 'node:net';
import type { NextFunction, Request, Response } from 'express';

/** Headers the CMS server sends with the browser's IP and the proof it set it. */
export const CLIENT_IP_HEADER = 'x-client-ip';
export const PROXY_SECRET_HEADER = 'x-cms-proxy-secret';

export type RequestWithClientIp = Request & { clientIp?: string };

function sameSecret(presented: string, expected: string): boolean {
  const a = Buffer.from(presented);
  const b = Buffer.from(expected);
  return a.length === b.length && timingSafeEqual(a, b);
}

/**
 * The IP a request really comes from. Requests from the CMS server all share its IP, so
 * the CMS forwards the browser's in X-Client-IP; that header is believed only next to the
 * shared secret, so a client calling the API directly can't make one up. Anything else
 * uses the connection's IP.
 */
export function clientIp(
  request: Pick<Request, 'ip' | 'headers'>,
  proxySecret: string | undefined,
): string {
  const forwarded = request.headers[CLIENT_IP_HEADER];
  const secret = request.headers[PROXY_SECRET_HEADER];
  if (
    proxySecret &&
    typeof secret === 'string' &&
    sameSecret(secret, proxySecret) &&
    typeof forwarded === 'string' &&
    isIP(forwarded)
  ) {
    return forwarded;
  }
  return request.ip ?? '';
}

/** Sets request.clientIp for the rate limits (see clientIp). */
export function clientIpMiddleware(proxySecret: string | undefined) {
  return (request: RequestWithClientIp, _: Response, next: NextFunction) => {
    request.clientIp = clientIp(request, proxySecret);
    next();
  };
}
