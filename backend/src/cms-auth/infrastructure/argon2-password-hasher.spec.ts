import { Argon2PasswordHasher } from './argon2-password-hasher.js';

describe('Argon2PasswordHasher', () => {
  const passwords = new Argon2PasswordHasher();

  it('hashes with Argon2id and verifies the right password', async () => {
    const hash = await passwords.hash('correct horse battery staple');

    expect(hash).toMatch(/^\$argon2id\$/);
    await expect(
      passwords.verify(hash, 'correct horse battery staple'),
    ).resolves.toBe(true);
    await expect(passwords.verify(hash, 'wrong password')).resolves.toBe(false);
  });

  it('salts every hash', async () => {
    const [a, b] = await Promise.all([
      passwords.hash('same password'),
      passwords.hash('same password'),
    ]);

    expect(a).not.toBe(b);
  });

  it('returns false (not an error) for unknown users or corrupt hashes', async () => {
    await expect(passwords.verify(undefined, 'anything')).resolves.toBe(false);
    await expect(passwords.verify('not-a-hash', 'anything')).resolves.toBe(
      false,
    );
  });
});
