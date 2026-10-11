import { Catch, HttpStatus } from '@nestjs/common';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  CannotDeleteSelfError,
  CannotResetOwnPasswordError,
  CmsEmailTakenError,
  CmsUserNotFoundError,
  PasswordUnchangedError,
  WrongCurrentPasswordError,
} from '../domain/cms-user-errors.js';

@Catch(DomainError)
export class CmsUsersErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [CmsEmailTakenError, HttpStatus.CONFLICT],
    [CannotDeleteSelfError, HttpStatus.BAD_REQUEST],
    [CmsUserNotFoundError, HttpStatus.NOT_FOUND],
    [WrongCurrentPasswordError, HttpStatus.BAD_REQUEST],
    [PasswordUnchangedError, HttpStatus.BAD_REQUEST],
    [CannotResetOwnPasswordError, HttpStatus.BAD_REQUEST],
  ]);
}
