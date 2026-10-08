export type AuditActorType = 'cms_user' | 'member';

/** JSON-serialisable snapshot of an entity, stored before/after a change. */
export type AuditSnapshot = Record<string, string | number | boolean | null>;

export interface AuditEntry {
  actorType: AuditActorType;
  actorId: string;
  /** e.g. "cms_user.create". */
  action: string;
  entityType: string;
  entityId: string;
  before?: AuditSnapshot;
  after?: AuditSnapshot;
}

/** Records who changed what. Implementations write inside the current unit of work. */
export abstract class AuditTrail {
  abstract record(entry: AuditEntry): Promise<void>;
}
