/**
 * Reversible encryption for secrets the API must hand out again later (device secrets are
 * sent to authorised apps, see ADR-0004), so they can't be hashed like passwords.
 */
export abstract class SecretCipher {
  abstract encrypt(plaintext: string): string;
  /** Throws if the value was tampered with or encrypted with another key. */
  abstract decrypt(encrypted: string): string;
}
