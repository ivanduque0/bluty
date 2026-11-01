import { Catch, HttpStatus } from '@nestjs/common';
import { DeviceMismatchError } from '../../app-auth/domain/app-auth-errors.js';
import { GateNotFoundError } from '../../gates/domain/gate-errors.js';
import { MembershipNotFoundError } from '../../memberships/domain/membership-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import { EventIdTakenError } from '../domain/remote-opening-errors.js';

@Catch(DomainError)
export class RemoteOpeningErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [MembershipNotFoundError, HttpStatus.NOT_FOUND],
    [GateNotFoundError, HttpStatus.NOT_FOUND],
    [DeviceMismatchError, HttpStatus.CONFLICT],
    [EventIdTakenError, HttpStatus.CONFLICT],
  ]);
}
