import { clientIp } from './client-ip.js';

const SECRET = 'a-shared-secret-of-at-least-32-characters';
const request = (headers: Record<string, string | undefined>) => ({
  ip: '10.0.0.5',
  headers,
});

describe('clientIp', () => {
  it("believes the CMS's X-Client-IP when it carries the shared secret", () => {
    expect(
      clientIp(
        request({ 'x-client-ip': '200.1.1.1', 'x-cms-proxy-secret': SECRET }),
        SECRET,
      ),
    ).toBe('200.1.1.1');
  });

  it('ignores X-Client-IP without the secret, or with a wrong one', () => {
    for (const headers of [
      { 'x-client-ip': '1.2.3.4' },
      { 'x-client-ip': '1.2.3.4', 'x-cms-proxy-secret': 'wrong' },
      { 'x-client-ip': '1.2.3.4', 'x-cms-proxy-secret': `${SECRET}x` },
    ]) {
      expect(clientIp(request(headers), SECRET)).toBe('10.0.0.5');
    }
  });

  it('never trusts the header when no secret is configured', () => {
    expect(
      clientIp(
        request({ 'x-client-ip': '1.2.3.4', 'x-cms-proxy-secret': '' }),
        undefined,
      ),
    ).toBe('10.0.0.5');
  });

  it('ignores a forwarded value that is not an IP', () => {
    expect(
      clientIp(
        request({ 'x-client-ip': 'not-an-ip', 'x-cms-proxy-secret': SECRET }),
        SECRET,
      ),
    ).toBe('10.0.0.5');
  });
});
