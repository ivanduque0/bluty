import { DomainError } from '../../shared/domain/domain-error.js';

export class GateNotFoundError extends DomainError {
  readonly code = 'GATE_NOT_FOUND';

  constructor() {
    super('Gate not found in this contract');
  }
}

export class GateNameTakenError extends DomainError {
  readonly code = 'GATE_NAME_TAKEN';

  constructor() {
    super('This contract already has an active gate with this name');
  }
}
