import type { SessionRevoker } from '../../../cms-auth/application/ports/refresh-token.repository.js';
import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { CmsUserRepository } from './cms-user.repository.js';

/** Repositories bound to a single transaction. */
export interface CmsUsersTransaction {
  users: CmsUserRepository;
  sessions: SessionRevoker;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class CmsUsersUnitOfWork {
  abstract run<T>(work: (tx: CmsUsersTransaction) => Promise<T>): Promise<T>;
}
