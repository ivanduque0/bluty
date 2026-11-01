import { DomainError } from '../../shared/domain/domain-error.js';

/** The app sent an eventId the log already has for another opening. */
export class EventIdTakenError extends DomainError {
  readonly code = 'EVENT_ID_TAKEN';

  constructor() {
    super('This eventId is already used by another access event');
  }
}
