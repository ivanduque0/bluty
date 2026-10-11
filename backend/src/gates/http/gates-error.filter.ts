import { Catch, HttpStatus } from '@nestjs/common';
import { ContractNotFoundError } from '../../contracts/domain/contract-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  GateHasActuatorError,
  GateNameTakenError,
  GateNotFoundError,
} from '../domain/gate-errors.js';

@Catch(DomainError)
export class GatesErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [GateNotFoundError, HttpStatus.NOT_FOUND],
    [GateNameTakenError, HttpStatus.CONFLICT],
    [GateHasActuatorError, HttpStatus.CONFLICT],
  ]);
}
