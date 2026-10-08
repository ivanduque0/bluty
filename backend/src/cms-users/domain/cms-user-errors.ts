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
