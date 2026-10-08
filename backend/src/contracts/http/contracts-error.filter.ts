import { Catch, HttpStatus } from '@nestjs/common';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  ContractNotFoundError,
  InvalidTimeZoneError,
} from '../domain/contract-errors.js';

@Catch(DomainError)
export class ContractsErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [InvalidTimeZoneError, HttpStatus.BAD_REQUEST],
  ]);
}
