import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

/** An apartment (or house, office…) inside a contract. Labels are unique among active units. */
export interface Unit {
  id: string;
  contractId: string;
  /** e.g. "Apt 4B". */
  label: string;
  createdAt: Date;
  updatedAt: Date;
  deletedAt: Date | null;
}

export function unitSnapshot(unit: Unit): AuditSnapshot {
  return { id: unit.id, contractId: unit.contractId, label: unit.label };
}
