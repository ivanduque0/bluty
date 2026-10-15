import { Catch, HttpStatus } from '@nestjs/common';
import { DeviceMismatchError } from '../../app-auth/domain/app-auth-errors.js';
import { ContractNotFoundError } from '../../contracts/domain/contract-errors.js';
import { NotPrimaryOfUnitError } from '../../memberships/domain/membership-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import { InvalidCursorError } from '../domain/access-event-errors.js';

@Catch(DomainError)
export class AccessEventsErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [InvalidCursorError, HttpStatus.BAD_REQUEST],
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [DeviceMismatchError, HttpStatus.CONFLICT],
    [NotPrimaryOfUnitError, HttpStatus.FORBIDDEN],
  ]);
}
