import { DomainError } from '../../shared/domain/domain-error.js';

/** The number has no membership in any active unit: never added, or removed from all. */
export class NotRegisteredError extends DomainError {
  readonly code = 'NOT_REGISTERED';

  constructor() {
    super('This number has no access to any building');
  }
}

/** The account is bound to another phone; only the CMS can release it (ADR-0007). */
export class DeviceMismatchError extends DomainError {
  readonly code = 'DEVICE_MISMATCH';

  constructor() {
    super('This number is already registered on another device');
  }
}

export class InvalidAppRefreshTokenError extends DomainError {
  readonly code = 'INVALID_REFRESH_TOKEN';

  constructor() {
    super('Invalid or expired refresh token');
  }
}

export class AppUserNotFoundError extends DomainError {
  readonly code = 'APP_USER_NOT_FOUND';

  constructor() {
    super('App user not found');
  }
}

export class NoActiveDeviceError extends DomainError {
  readonly code = 'NO_ACTIVE_DEVICE';

  constructor() {
    super('This user has no device to release');
  }
}
