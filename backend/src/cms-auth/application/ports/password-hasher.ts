export abstract class PasswordHasher {
  abstract hash(password: string): Promise<string>;
  /**
   * Must take about the same time when `hash` is undefined (unknown user), so response
   * timing doesn't reveal which emails exist. Never throws: invalid hashes return false.
   */
  abstract verify(hash: string | undefined, password: string): Promise<boolean>;
}
