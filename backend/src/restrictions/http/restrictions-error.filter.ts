import { Catch, HttpStatus } from '@nestjs/common';
import { ContractNotFoundError } from '../../contracts/domain/contract-errors.js';
import { GateNotFoundError } from '../../gates/domain/gate-errors.js';
import {
  MemberNotManageableError,
  MembershipNotFoundError,
  NotPrimaryOfUnitError,
  SetByAdministrationError,
} from '../../memberships/domain/membership-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import { UnitNotFoundError } from '../../units/domain/unit-errors.js';
import {
  CmsOnlyRestrictionLevelError,
  RestrictionNotFoundError,
} from '../domain/restriction-errors.js';

@Catch(DomainError)
export class RestrictionsErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [UnitNotFoundError, HttpStatus.NOT_FOUND],
    [MembershipNotFoundError, HttpStatus.NOT_FOUND],
    [GateNotFoundError, HttpStatus.NOT_FOUND],
    [RestrictionNotFoundError, HttpStatus.NOT_FOUND],
    [NotPrimaryOfUnitError, HttpStatus.FORBIDDEN],
    [MemberNotManageableError, HttpStatus.FORBIDDEN],
    [SetByAdministrationError, HttpStatus.FORBIDDEN],
    [CmsOnlyRestrictionLevelError, HttpStatus.FORBIDDEN],
  ]);
}
