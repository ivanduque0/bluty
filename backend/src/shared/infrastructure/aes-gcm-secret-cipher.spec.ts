import { randomBytes } from 'node:crypto';
import { AesGcmSecretCipher } from './aes-gcm-secret-cipher.js';

const newKey = () => randomBytes(32).toString('base64url');

describe('AesGcmSecretCipher', () => {
  const cipher = new AesGcmSecretCipher(newKey());

  it('round-trips a value, with a different ciphertext each time', () => {
    const first = cipher.encrypt('device-secret');
    const second = cipher.encrypt('device-secret');

    expect(first).toMatch(/^v1\./);
    expect(first).not.toBe(second);
    expect(cipher.decrypt(first)).toBe('device-secret');
    expect(cipher.decrypt(second)).toBe('device-secret');
  });

  it('rejects tampered values and values encrypted with another key', () => {
    const encrypted = cipher.encrypt('device-secret');
    const [version, iv, tag, data] = encrypted.split('.');
    const flipped = Buffer.from(data!, 'base64url');
    flipped[0] = flipped[0]! ^ 1;

    expect(() =>
      cipher.decrypt(
        [version, iv, tag, flipped.toString('base64url')].join('.'),
      ),
    ).toThrow();
    expect(() => new AesGcmSecretCipher(newKey()).decrypt(encrypted)).toThrow();
    expect(() => cipher.decrypt('plain-text')).toThrow(/Unsupported/);
  });

  it('requires a 32-byte key', () => {
    expect(() => new AesGcmSecretCipher('c2hvcnQ')).toThrow(/32 bytes/);
  });
});
