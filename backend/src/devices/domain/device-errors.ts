import { DomainError } from '../../shared/domain/domain-error.js';

export class ControllerNotFoundError extends DomainError {
  readonly code = 'CONTROLLER_NOT_FOUND';

  constructor() {
    super('Controller not found in this contract');
  }
}

export class ActuatorNotFoundError extends DomainError {
  readonly code = 'ACTUATOR_NOT_FOUND';

  constructor() {
    super('Actuator not found in this contract');
  }
}

export class ControllerNameTakenError extends DomainError {
  readonly code = 'CONTROLLER_NAME_TAKEN';

  constructor() {
    super('This contract already has a controller with this name');
  }
}

/** Controllers and actuators of a contract share the site's local network. */
export class IpAddressTakenError extends DomainError {
  readonly code = 'IP_ADDRESS_TAKEN';

  constructor() {
    super(
      'Another controller or actuator of this contract already uses this IP address',
    );
  }
}

export class GateAlreadyHasActuatorError extends DomainError {
  readonly code = 'GATE_ALREADY_HAS_ACTUATOR';

  constructor() {
    super('This gate already has an actuator');
  }
}

export class DeviceLinkExistsError extends DomainError {
  readonly code = 'DEVICE_LINK_EXISTS';

  constructor() {
    super('This controller is already linked to this actuator');
  }
}

export class DeviceLinkNotFoundError extends DomainError {
  readonly code = 'DEVICE_LINK_NOT_FOUND';

  constructor() {
    super('This controller is not linked to this actuator');
  }
}
