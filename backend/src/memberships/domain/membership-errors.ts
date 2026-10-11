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
