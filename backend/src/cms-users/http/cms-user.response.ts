import type { CmsRole } from '../../cms-auth/domain/cms-role.js';
import type { CmsUser } from '../domain/cms-user.js';

/** Public shape of a CMS user. Never includes the password hash. */
export interface CmsUserResponse {
  id: string;
  email: string;
  fullName: string;
  role: CmsRole;
  createdAt: Date;
}

export function toCmsUserResponse(user: CmsUser): CmsUserResponse {
  return {
    id: user.id,
    email: user.email,
    fullName: user.fullName,
    role: user.role,
    createdAt: user.createdAt,
  };
}
