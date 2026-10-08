import { Injectable } from '@nestjs/common';
import argon2 from 'argon2';
import { PasswordHasher } from '../application/ports/password-hasher.js';

/**
 * Argon2id (library defaults follow the OWASP recommendation). A dummy hash is verified
 * when the user doesn't exist, so login takes about the same time either way.
 */
@Injectable()
export class Argon2PasswordHasher extends PasswordHasher {
  private readonly dummyHash = argon2.hash('dummy-password-for-timing');

  hash(password: string): Promise<string> {
    return argon2.hash(password, { type: argon2.argon2id });
  }

  async verify(hash: string | undefined, password: string): Promise<boolean> {
    try {
      return await argon2.verify(hash ?? (await this.dummyHash), password);
    } catch {
      return false;
    }
  }
}
