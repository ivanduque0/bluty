import { DomainError } from '../../shared/domain/domain-error.js';

export class RestrictionNotFoundError extends DomainError {
  readonly code = 'RESTRICTION_NOT_FOUND';

  constructor() {
    super('There is no such restriction at this level');
  }
}
