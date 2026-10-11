import { Catch, HttpStatus } from '@nestjs/common';
import { ContractNotFoundError } from '../../contracts/domain/contract-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import { UnitNotFoundError } from '../../units/domain/unit-errors.js';
import {
  AppUserEmailTakenError,
  InvalidAppUserCursorError,
  FullNameRequiredError,
  InvalidPhoneError,
  InvalidScheduleError,
  MemberAlreadyInUnitError,
  MemberLimitExceededError,
  MembershipAlreadySuspendedError,
  MembershipNotFoundError,
  MembershipNotSuspendedError,
  MemberNotManageableError,
  NotPrimaryOfUnitError,
  SetByAdministrationError,
} from '../domain/membership-errors.js';

@Catch(DomainError)
export class MembershipsErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [UnitNotFoundError, HttpStatus.NOT_FOUND],
    [MembershipNotFoundError, HttpStatus.NOT_FOUND],
    [InvalidPhoneError, HttpStatus.BAD_REQUEST],
    [InvalidAppUserCursorError, HttpStatus.BAD_REQUEST],
    [InvalidScheduleError, HttpStatus.BAD_REQUEST],
    [FullNameRequiredError, HttpStatus.BAD_REQUEST],
    [NotPrimaryOfUnitError, HttpStatus.FORBIDDEN],
    [MemberNotManageableError, HttpStatus.FORBIDDEN],
    [SetByAdministrationError, HttpStatus.FORBIDDEN],
    [MemberLimitExceededError, HttpStatus.CONFLICT],
    [MemberAlreadyInUnitError, HttpStatus.CONFLICT],
    [AppUserEmailTakenError, HttpStatus.CONFLICT],
    [MembershipAlreadySuspendedError, HttpStatus.CONFLICT],
    [MembershipNotSuspendedError, HttpStatus.CONFLICT],
  ]);
}
