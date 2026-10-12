import { afterEach, describe, expect, it, vi } from 'vitest';
import { browserIp, clientIpHeaders } from './client-ip';

afterEach(() => vi.unstubAllEnvs());

describe('browserIp', () => {
  it('takes the entry added by the trusted proxies, not what the browser sent', () => {
    // A browser can send "X-Forwarded-For: 1.2.3.4"; the load balancer appends the real IP.
    expect(browserIp('1.2.3.4, 200.1.1.1', 1)).toBe('200.1.1.1');
    expect(browserIp('1.2.3.4, 200.1.1.1, 10.0.0.2', 2)).toBe('200.1.1.1');
  });

  it('trusts nothing without a proxy in front', () => {
    expect(browserIp('200.1.1.1', 0)).toBeUndefined();
  });

  it('ignores a chain too short or an entry that is not an IP', () => {
    expect(browserIp('200.1.1.1', 2)).toBeUndefined();
    expect(browserIp('unknown', 1)).toBeUndefined();
    expect(browserIp(null, 1)).toBeUndefined();
  });

  it('accepts IPv6', () => {
    expect(browserIp('2001:db8::1', 1)).toBe('2001:db8::1');
  });
});

describe('clientIpHeaders', () => {
  it('sends the IP with the shared secret', () => {
    vi.stubEnv('TRUSTED_PROXY_HOPS', '1');

    expect(clientIpHeaders('200.1.1.1', 'the-secret')).toEqual({
      'X-Client-IP': '200.1.1.1',
      'X-CMS-Proxy-Secret': 'the-secret',
    });
  });

  it('sends nothing without the secret or without a trusted IP', () => {
    vi.stubEnv('TRUSTED_PROXY_HOPS', '1');
    expect(clientIpHeaders('200.1.1.1', undefined)).toEqual({});

    vi.stubEnv('TRUSTED_PROXY_HOPS', '0');
    expect(clientIpHeaders('200.1.1.1', 'the-secret')).toEqual({});
  });
});
