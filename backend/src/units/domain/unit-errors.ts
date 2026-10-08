import { DomainError } from '../../shared/domain/domain-error.js';

export class UnitNotFoundError extends DomainError {
  readonly code = 'UNIT_NOT_FOUND';

  constructor() {
    super('Unit not found in this contract');
  }
}

export class UnitLabelTakenError extends DomainError {
  readonly code = 'UNIT_LABEL_TAKEN';

  constructor() {
    super('This contract already has an active unit with this label');
  }
}
