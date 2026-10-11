import { DomainError } from '../../shared/domain/domain-error.js';

export class RestrictionNotFoundError extends DomainError {
  readonly code = 'RESTRICTION_NOT_FOUND';

  constructor() {
    super('There is no such restriction at this level');
  }
}

/** Primary members restrict their unit's members; unit and contract levels are CMS-only. */
export class CmsOnlyRestrictionLevelError extends DomainError {
  readonly code = 'CMS_ONLY_RESTRICTION_LEVEL';

  constructor() {
    super(
      'Only the administration can set restrictions for a whole unit or contract',
    );
  }
}
