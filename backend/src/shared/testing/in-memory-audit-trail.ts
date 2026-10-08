import {
  AuditTrail,
  type AuditEntry,
} from '../application/ports/audit-trail.js';

export class InMemoryAuditTrail extends AuditTrail {
  readonly entries: AuditEntry[] = [];

  record(entry: AuditEntry): Promise<void> {
    this.entries.push(entry);
    return Promise.resolve();
  }
}
