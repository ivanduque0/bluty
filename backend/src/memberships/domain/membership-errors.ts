import { DomainError } from '../../shared/domain/domain-error.js';
import type { MembershipRole } from './membership.js';

const ROLE_LABEL: Record<MembershipRole, string> = {
  primary: 'primary members',
  secondary: 'secondary members',
  employee: 'employees',
};

/** The unit is at or above the contract's limit for the role (suspended members count). */
export class MemberLimitExceededError extends DomainError {
  readonly code = 'MEMBER_LIMIT_EXCEEDED';

  constructor(
    unitLabel: string,
    role: MembershipRole,
    current: number,
    limit: number,
  ) {
    super(
      `Unit ${unitLabel} already has ${current} of ${limit} ${ROLE_LABEL[role]} allowed by this contract`,
    );
  }
}

export class MemberAlreadyInUnitError extends DomainError {
  readonly code = 'MEMBER_ALREADY_IN_UNIT';

  constructor() {
    super('This person is already a member of the unit');
  }
}

export class MembershipNotFoundError extends DomainError {
  readonly code = 'MEMBERSHIP_NOT_FOUND';

  constructor() {
    super('Member not found in this unit');
  }
}

export class InvalidPhoneError extends DomainError {
  readonly code = 'INVALID_PHONE';

  constructor(phone: string) {
    super(`"${phone}" is not a valid phone number`);
  }
}

export class AppUserEmailTakenError extends DomainError {
  readonly code = 'EMAIL_TAKEN';

  constructor() {
    super('This email already belongs to another app user');
  }
}

export class InvalidScheduleError extends DomainError {
  readonly code = 'INVALID_SCHEDULE';

  constructor(reason: string) {
    super(reason);
  }
}

export class MembershipAlreadySuspendedError extends DomainError {
  readonly code = 'MEMBERSHIP_ALREADY_SUSPENDED';

  constructor() {
    super('This member is already suspended');
  }
}

export class MembershipNotSuspendedError extends DomainError {
  readonly code = 'MEMBERSHIP_NOT_SUSPENDED';

  constructor() {
    super('This member is not suspended');
  }
}

/** New users need a name; existing ones keep theirs (it's shared across units). */
export class FullNameRequiredError extends DomainError {
  readonly code = 'FULL_NAME_REQUIRED';

  constructor() {
    super('This phone has no account yet: a full name is required');
  }
}

/** The app user isn't an active, non-suspended primary member of the unit. */
export class NotPrimaryOfUnitError extends DomainError {
  readonly code = 'NOT_PRIMARY_OF_UNIT';

  constructor() {
    super('Only active primary members of this unit can manage it');
  }
}

/** Primary members manage secondary members and employees; primaries are CMS-only. */
export class MemberNotManageableError extends DomainError {
  readonly code = 'MEMBER_NOT_MANAGEABLE';

  constructor() {
    super('Primary members can only be managed by the administration');
  }
}

/** A suspension or restriction set by the administration can only be undone by it. */
export class SetByAdministrationError extends DomainError {
  readonly code = 'SET_BY_ADMINISTRATION';

  constructor() {
    super('Only the administration can undo this');
  }
}

export class InvalidAppUserCursorError extends DomainError {
  readonly code = 'INVALID_CURSOR';

  constructor() {
    super('The cursor is not valid');
  }
}
