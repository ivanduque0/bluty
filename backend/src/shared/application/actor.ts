import type { AuditActorType } from './ports/audit-trail.js';

/**
 * Who makes a change: a CMS user, or a primary member acting from the app (id = the
 * membership they act through, so the audit log shows in which unit and with which role).
 */
export interface Actor {
  type: AuditActorType;
  id: string;
}

export function cmsActor(principal: { id: string }): Actor {
  return { type: 'cms_user', id: principal.id };
}
