import type { CmsRole } from '../../cms-auth/domain/cms-role.js';
import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

export interface CmsUser {
  id: string;
  email: string;
  fullName: string;
  role: CmsRole;
  passwordHash: string;
  createdAt: Date;
  deletedAt: Date | null;
}

/** What the audit log stores about a CMS user: never the password hash. */
export function cmsUserSnapshot(user: CmsUser): AuditSnapshot {
  return {
    id: user.id,
    email: user.email,
    fullName: user.fullName,
    role: user.role,
    createdAt: user.createdAt.toISOString(),
  };
}
