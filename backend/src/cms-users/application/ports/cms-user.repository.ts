import type { CmsRole } from '../../../cms-auth/domain/cms-role.js';
import type { CmsUser } from '../../domain/cms-user.js';

export interface NewCmsUser {
  email: string;
  fullName: string;
  role: CmsRole;
  passwordHash: string;
}

export abstract class CmsUserRepository {
  abstract findActiveById(id: string): Promise<CmsUser | null>;
  /** Including soft-deleted users: emails are never reused. */
  abstract existsByEmail(email: string): Promise<boolean>;
  abstract listActive(): Promise<CmsUser[]>;
  /** Throws CmsEmailTakenError if the email is already used. */
  abstract create(user: NewCmsUser): Promise<CmsUser>;
  abstract softDelete(id: string, at: Date): Promise<void>;
  abstract updatePasswordHash(id: string, passwordHash: string): Promise<void>;
}
