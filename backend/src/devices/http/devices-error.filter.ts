import { Catch, HttpStatus } from '@nestjs/common';
import { ContractNotFoundError } from '../../contracts/domain/contract-errors.js';
import { GateNotFoundError } from '../../gates/domain/gate-errors.js';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  ActuatorNotFoundError,
  ControllerNameTakenError,
  ControllerNotFoundError,
  DeviceLinkExistsError,
  DeviceLinkNotFoundError,
  GateAlreadyHasActuatorError,
  IpAddressTakenError,
} from '../domain/device-errors.js';

@Catch(DomainError)
export class DevicesErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [GateNotFoundError, HttpStatus.NOT_FOUND],
    [ControllerNotFoundError, HttpStatus.NOT_FOUND],
    [ActuatorNotFoundError, HttpStatus.NOT_FOUND],
    [DeviceLinkNotFoundError, HttpStatus.NOT_FOUND],
    [ControllerNameTakenError, HttpStatus.CONFLICT],
    [IpAddressTakenError, HttpStatus.CONFLICT],
    [GateAlreadyHasActuatorError, HttpStatus.CONFLICT],
    [DeviceLinkExistsError, HttpStatus.CONFLICT],
  ]);
}
