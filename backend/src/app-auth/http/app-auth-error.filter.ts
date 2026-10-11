import { Catch, HttpStatus } from '@nestjs/common';
import { InvalidPhoneError } from '../../memberships/domain/membership-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  AppUserNotFoundError,
  DeviceMismatchError,
  InvalidAppRefreshTokenError,
  NoActiveDeviceError,
  NotRegisteredError,
} from '../domain/app-auth-errors.js';

@Catch(DomainError)
export class AppAuthErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [InvalidPhoneError, HttpStatus.BAD_REQUEST],
    [NotRegisteredError, HttpStatus.UNAUTHORIZED],
    [InvalidAppRefreshTokenError, HttpStatus.UNAUTHORIZED],
    [DeviceMismatchError, HttpStatus.CONFLICT],
    [AppUserNotFoundError, HttpStatus.NOT_FOUND],
    [NoActiveDeviceError, HttpStatus.NOT_FOUND],
  ]);
}
