import { DomainError } from '../../shared/domain/domain-error.js';

export class CmsEmailTakenError extends DomainError {
  readonly code = 'EMAIL_TAKEN';

  constructor() {
    super('A CMS user with this email already exists');
  }
}

export class CannotDeleteSelfError extends DomainError {
  readonly code = 'CANNOT_DELETE_SELF';

  constructor() {
    super('You cannot delete your own account');
  }
}

export class CmsUserNotFoundError extends DomainError {
  readonly code = 'CMS_USER_NOT_FOUND';

  constructor() {
    super('CMS user not found');
  }
}

/** 400, not 401: the session is fine, only the password typed to confirm it is wrong. */
export class WrongCurrentPasswordError extends DomainError {
  readonly code = 'WRONG_CURRENT_PASSWORD';

  constructor() {
    super('The current password is not correct');
  }
}

export class PasswordUnchangedError extends DomainError {
  readonly code = 'PASSWORD_UNCHANGED';

  constructor() {
    super('The new password must be different from the current one');
  }
}

/** Super admins change their own password like everyone else: with the current one. */
export class CannotResetOwnPasswordError extends DomainError {
  readonly code = 'CANNOT_RESET_OWN_PASSWORD';

  constructor() {
    super('Use the change-password endpoint for your own account');
  }
}
