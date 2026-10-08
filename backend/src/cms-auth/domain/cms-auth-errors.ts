import { DomainError } from '../../shared/domain/domain-error.js';

/** Same error for unknown email, wrong password or deleted account, so emails can't be enumerated. */
export class InvalidCredentialsError extends DomainError {
  readonly code = 'INVALID_CREDENTIALS';

  constructor() {
    super('Invalid email or password');
  }
}

export class InvalidRefreshTokenError extends DomainError {
  readonly code = 'INVALID_REFRESH_TOKEN';

  constructor() {
    super('Invalid or expired refresh token');
  }
}

/** The authenticated account no longer exists (e.g. deleted after the token was issued). */
export class CmsAccountNotFoundError extends DomainError {
  readonly code = 'CMS_ACCOUNT_NOT_FOUND';

  constructor() {
    super('CMS account not found');
  }
}
