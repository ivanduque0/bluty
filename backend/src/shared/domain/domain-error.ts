/**
 * Base class for business rule violations. The domain and application layers throw these;
 * the HTTP layer translates each `code` into a status code (see the module's error filter).
 */
export abstract class DomainError extends Error {
  abstract readonly code: string;

  constructor(message: string) {
    super(message);
    this.name = new.target.name;
  }
}
