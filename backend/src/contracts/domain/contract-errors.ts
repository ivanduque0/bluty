import { DomainError } from '../../shared/domain/domain-error.js';

export class ContractNotFoundError extends DomainError {
  readonly code = 'CONTRACT_NOT_FOUND';

  constructor() {
    super('Contract not found');
  }
}

export class InvalidTimeZoneError extends DomainError {
  readonly code = 'INVALID_TIME_ZONE';

  constructor(timeZone: string) {
    super(
      `Unknown time zone "${timeZone}". Use an IANA name, e.g. "America/Bogota"`,
    );
  }
}
