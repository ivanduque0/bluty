import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

/** A gate, door or barrier of a contract. Names are unique among active gates. */
export interface Gate {
  id: string;
  contractId: string;
  /** e.g. "Main gate". */
  name: string;
  createdAt: Date;
  updatedAt: Date;
  deletedAt: Date | null;
}

export function gateSnapshot(gate: Gate): AuditSnapshot {
  return { id: gate.id, contractId: gate.contractId, name: gate.name };
}
