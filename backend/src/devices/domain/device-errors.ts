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

export class NetworkNotFoundError extends DomainError {
  readonly code = 'NETWORK_NOT_FOUND';

  constructor() {
    super('Device network not found in this contract');
  }
}

export class NetworkNameTakenError extends DomainError {
  readonly code = 'NETWORK_NAME_TAKEN';

  constructor() {
    super('This contract already has a device network with this name');
  }
}

export class NetworkInUseError extends DomainError {
  readonly code = 'NETWORK_IN_USE';

  constructor() {
    super(
      'Controllers or actuators are anchored to this network: move them to another one first',
    );
  }
}

/** A netmask must be ones followed by zeros, e.g. 255.255.255.0. */
export class InvalidNetmaskError extends DomainError {
  readonly code = 'INVALID_NETMASK';

  constructor() {
    super('The netmask is not a valid IPv4 netmask');
  }
}

export class InvalidGatewayError extends DomainError {
  readonly code = 'INVALID_GATEWAY';

  constructor() {
    super(
      'The gateway must be a host address of the network it defines with the netmask',
    );
  }
}

/** Changing a network's netmask or gateway would leave a device it holds outside it. */
export class DeviceIpOutsideNetworkError extends DomainError {
  readonly code = 'DEVICE_IP_OUTSIDE_NETWORK';

  constructor() {
    super(
      "A device anchored to this network would be outside it, or on the gateway's address",
    );
  }
}

export class IpOutsideNetworkError extends DomainError {
  readonly code = 'IP_OUTSIDE_NETWORK';

  constructor() {
    super(
      "The IP address must be a host of the device's network, other than its gateway",
    );
  }
}

/** Links only join devices on one network (ADR-0014): unlink before moving a device. */
export class DeviceLinkedInNetworkError extends DomainError {
  readonly code = 'DEVICE_LINKED_IN_NETWORK';

  constructor() {
    super(
      'This device is linked to devices on its current network: unlink it first',
    );
  }
}

export class DifferentNetworkError extends DomainError {
  readonly code = 'DIFFERENT_NETWORK';

  constructor() {
    super('The controller and the actuator are on different networks');
  }
}

export class DeviceWithoutNetworkError extends DomainError {
  readonly code = 'DEVICE_WITHOUT_NETWORK';

  constructor() {
    super('The device is not anchored to a network yet');
  }
}
