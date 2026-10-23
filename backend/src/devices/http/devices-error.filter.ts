import { Catch, HttpStatus } from '@nestjs/common';
import { WrongCurrentPasswordError } from '../../cms-users/domain/cms-user-errors.js';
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
  DeviceIpOutsideNetworkError,
  DeviceLinkedInNetworkError,
  DeviceLinkExistsError,
  DeviceLinkNotFoundError,
  DeviceWithoutNetworkError,
  DifferentNetworkError,
  GateAlreadyHasActuatorError,
  InvalidGatewayError,
  InvalidNetmaskError,
  IpAddressTakenError,
  IpOutsideNetworkError,
  NetworkInUseError,
  NetworkNameTakenError,
  NetworkNotFoundError,
} from '../domain/device-errors.js';

@Catch(DomainError)
export class DevicesErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [ContractNotFoundError, HttpStatus.NOT_FOUND],
    [GateNotFoundError, HttpStatus.NOT_FOUND],
    [ControllerNotFoundError, HttpStatus.NOT_FOUND],
    [ActuatorNotFoundError, HttpStatus.NOT_FOUND],
    [DeviceLinkNotFoundError, HttpStatus.NOT_FOUND],
    [NetworkNotFoundError, HttpStatus.NOT_FOUND],
    [ControllerNameTakenError, HttpStatus.CONFLICT],
    [IpAddressTakenError, HttpStatus.CONFLICT],
    [GateAlreadyHasActuatorError, HttpStatus.CONFLICT],
    [DeviceLinkExistsError, HttpStatus.CONFLICT],
    [NetworkNameTakenError, HttpStatus.CONFLICT],
    [NetworkInUseError, HttpStatus.CONFLICT],
    [DeviceIpOutsideNetworkError, HttpStatus.CONFLICT],
    [DeviceLinkedInNetworkError, HttpStatus.CONFLICT],
    [DifferentNetworkError, HttpStatus.CONFLICT],
    [DeviceWithoutNetworkError, HttpStatus.CONFLICT],
    // What was sent doesn't describe a network, or a host of it.
    [InvalidNetmaskError, HttpStatus.BAD_REQUEST],
    [InvalidGatewayError, HttpStatus.BAD_REQUEST],
    [IpOutsideNetworkError, HttpStatus.BAD_REQUEST],
    // Provisioning data asks for the caller's password, like changing it.
    [WrongCurrentPasswordError, HttpStatus.BAD_REQUEST],
  ]);
}
