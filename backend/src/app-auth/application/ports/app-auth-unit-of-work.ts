import type { AuditTrail } from '../../../shared/application/ports/audit-trail.js';
import type { AppRefreshTokenRepository } from './app-refresh-token.repository.js';
import type { UserDeviceRepository } from './user-device.repository.js';

/**
 * Serialises device changes of a user (row lock on the user): two first logins from
 * different phones can't both bind, and a release can't interleave with a login.
 */
export abstract class AppUserLock {
  abstract lock(userId: string): Promise<void>;
}

/** Repositories bound to a single transaction. */
export interface AppAuthTransaction {
  userLock: AppUserLock;
  devices: UserDeviceRepository;
  refreshTokens: AppRefreshTokenRepository;
  audit: AuditTrail;
}

/** Runs work atomically: every change (and its audit entry) is saved, or none is. */
export abstract class AppAuthUnitOfWork {
  abstract run<T>(work: (tx: AppAuthTransaction) => Promise<T>): Promise<T>;
}
