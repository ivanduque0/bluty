/** Business rule violation (e.g. wrong credentials, duplicate email). */
export class DomainErrorResponseDto {
  /** @example 409 */
  statusCode: number;

  /**
   * Stable, machine-readable error code.
   * @example "EMAIL_TAKEN"
   */
  code: string;

  /** @example "A CMS user with this email already exists" */
  message: string;
}

/** Request body or parameters failed validation. */
export class ValidationErrorResponseDto {
  /** @example 400 */
  statusCode: number;

  /** @example ["email must be an email"] */
  message: string[];

  /** @example "Bad Request" */
  error: string;
}
