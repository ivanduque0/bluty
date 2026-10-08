import type { CmsRole } from '../../domain/cms-role.js';

/** What authentication needs to know about a CMS user. Accounts are managed by cms-users. */
export interface CmsAccount {
  id: string;
  email: string;
  fullName: string;
  role: CmsRole;
  passwordHash: string;
  createdAt: Date;
}

/** Read-only access to active (not deleted) CMS accounts. */
export abstract class CmsAccountRepository {
  abstract findActiveByEmail(email: string): Promise<CmsAccount | null>;
  abstract findActiveById(id: string): Promise<CmsAccount | null>;
}
