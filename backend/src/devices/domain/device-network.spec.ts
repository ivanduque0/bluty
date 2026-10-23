import { isSsid } from './device-network.js';

describe('SSID', () => {
  it('is 1 to 32 bytes in UTF-8, as 802.11 counts them, not characters', () => {
    expect(isSsid('a')).toBe(true);
    expect(isSsid('x'.repeat(32))).toBe(true);
    expect(isSsid('ñ'.repeat(16))).toBe(true);
    expect(isSsid('')).toBe(false);
    expect(isSsid('x'.repeat(33))).toBe(false);
    // 17 characters, 34 bytes.
    expect(isSsid('ñ'.repeat(17))).toBe(false);
  });

  it('has no control characters, which the provisioning image cannot carry', () => {
    expect(isSsid('Edificio Norte')).toBe(true);
    for (const ssid of ['a\tb', 'a\nb', 'a\u0000b', 'a\u007fb']) {
      expect(isSsid(ssid)).toBe(false);
    }
  });
});
