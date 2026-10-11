import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';
import { SecretCipher } from '../application/ports/secret-cipher.js';

const ALGORITHM = 'aes-256-gcm';
const VERSION = 'v1';

/**
 * AES-256-GCM with a random 96-bit IV per value. Stored as "v1.<iv>.<tag>.<ciphertext>"
 * (base64url parts): the version prefix leaves room to change algorithm or key later, and
 * the authentication tag makes any tampering fail on decrypt.
 */
export class AesGcmSecretCipher extends SecretCipher {
  private readonly key: Buffer;

  /** @param key 32 bytes encoded as base64url (DEVICE_SECRETS_KEY). */
  constructor(key: string) {
    super();
    this.key = Buffer.from(key, 'base64url');
    if (this.key.length !== 32) {
      throw new Error('The encryption key must be 32 bytes');
    }
  }

  encrypt(plaintext: string): string {
    const iv = randomBytes(12);
    const cipher = createCipheriv(ALGORITHM, this.key, iv);
    const ciphertext = Buffer.concat([
      cipher.update(plaintext, 'utf8'),
      cipher.final(),
    ]);
    return [VERSION, iv, cipher.getAuthTag(), ciphertext]
      .map((part) =>
        typeof part === 'string' ? part : part.toString('base64url'),
      )
      .join('.');
  }

  decrypt(encrypted: string): string {
    const [version, iv, tag, ciphertext] = encrypted.split('.');
    if (version !== VERSION || !iv || !tag || ciphertext === undefined) {
      throw new Error('Unsupported encrypted value');
    }
    const decipher = createDecipheriv(
      ALGORITHM,
      this.key,
      Buffer.from(iv, 'base64url'),
    );
    decipher.setAuthTag(Buffer.from(tag, 'base64url'));
    return Buffer.concat([
      decipher.update(Buffer.from(ciphertext, 'base64url')),
      decipher.final(),
    ]).toString('utf8');
  }
}
