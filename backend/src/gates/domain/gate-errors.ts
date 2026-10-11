import { DomainError } from '../../shared/domain/domain-error.js';

export class GateNotFoundError extends DomainError {
  readonly code = 'GATE_NOT_FOUND';

  constructor() {
    super('Gate not found in this contract');
  }
}

export class GateHasActuatorError extends DomainError {
  readonly code = 'GATE_HAS_ACTUATOR';

  constructor() {
    super('Remove the actuator installed on this gate before deleting it');
  }
}

export class GateNameTakenError extends DomainError {
  readonly code = 'GATE_NAME_TAKEN';

  constructor() {
    super('This contract already has an active gate with this name');
  }
}
