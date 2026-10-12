import { isIP } from 'node:net';

/**
 * Tells the API which browser a request comes from. Every call reaches the API from this
 * server, so without it the API's per-IP limits would treat all admins as one. The API
 * believes the IP only next to CMS_PROXY_SECRET, which only this server and the API know.
 */

/**
 * The browser's IP, read from X-Forwarded-For as written by the proxies in front of the
 * CMS. Browsers can send that header too, so only entries added by trusted proxies count:
 * with TRUSTED_PROXY_HOPS=1 (one load balancer in front), the last entry. With no proxy
 * (0, the default) there is no IP to trust, and none is forwarded.
 */
export function browserIp(
  forwardedFor: string | null | undefined,
  trustedHops = Number(process.env.TRUSTED_PROXY_HOPS ?? 0),
): string | undefined {
  if (!forwardedFor || !Number.isInteger(trustedHops) || trustedHops < 1) {
    return undefined;
  }
  const chain = forwardedFor
    .split(',')
    .map((entry) => entry.trim())
    .filter(Boolean);
  const ip = chain[chain.length - trustedHops];
  return ip && isIP(ip) ? ip : undefined;
}

/** Headers carrying the browser's IP to the API, or none when it isn't known. */
export function clientIpHeaders(
  forwardedFor: string | null | undefined,
  secret = process.env.CMS_PROXY_SECRET,
): Record<string, string> {
  const ip = browserIp(forwardedFor);
  return ip && secret
    ? { 'X-Client-IP': ip, 'X-CMS-Proxy-Secret': secret }
    : {};
}
