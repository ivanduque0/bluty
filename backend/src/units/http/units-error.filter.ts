import { Catch, HttpStatus } from '@nestjs/common';
import { ContractNotFoundError } from '../../contracts/domain/contract-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  UnitLabelTakenError,
  UnitNotFoundError,
} from '../domain/unit-errors.js';

@Catch(DomainError)
export class UnitsErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [UnitNotFoundError, HttpStatus.NOT_FOUND],
    [UnitLabelTakenError, HttpStatus.CONFLICT],
  ]);
}
