import { SecretCipher } from '../application/ports/secret-cipher.js';

/** Readable stand-in for unit tests: "s3cret" is stored as "encrypted(s3cret)". */
export class FakeSecretCipher extends SecretCipher {
  encrypt(plaintext: string): string {
    return `encrypted(${plaintext})`;
  }

  decrypt(encrypted: string): string {
    const match = /^encrypted\((.*)\)$/.exec(encrypted);
    if (!match) throw new Error('Not encrypted by FakeSecretCipher');
    return match[1]!;
  }
}
