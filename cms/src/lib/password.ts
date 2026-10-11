/** Same bounds as the API (OWASP: 12+ characters). */
export const PASSWORD_MIN = 12;
export const PASSWORD_MAX = 128;

/** Letters and digits that can't be confused when read aloud or copied by hand. */
const ALPHABET = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/** A random 16-character password (about 93 bits), for the person to change later. */
export function generatePassword(length = 16): string {
  const bytes = crypto.getRandomValues(new Uint8Array(length));
  // 256 isn't a multiple of the alphabet's size; skipping high bytes keeps it uniform.
  const limit = 256 - (256 % ALPHABET.length);
  let password = '';
  for (const byte of bytes) {
    if (byte < limit) password += ALPHABET[byte % ALPHABET.length];
  }
  return password.length === length
    ? password
    : password + generatePassword(length - password.length);
}

export type NewPasswordProblem = 'length' | 'mismatch';

/** Why a new password (and its confirmation, if asked) can't be used, or null. */
export function newPasswordProblem(
  password: string,
  confirmation?: string,
): NewPasswordProblem | null {
  if (password.length < PASSWORD_MIN || password.length > PASSWORD_MAX) {
    return 'length';
  }
  if (confirmation !== undefined && confirmation !== password)
    return 'mismatch';
  return null;
}
