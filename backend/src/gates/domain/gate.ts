import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

export const GATE_TYPES = ['vehicle', 'pedestrian'] as const;

/** Who a gate is for. The programmer picks how long its relay closes from it. */
export type GateType = (typeof GATE_TYPES)[number];

export const DEFAULT_GATE_TYPE: GateType = 'vehicle';

/** A gate, door or barrier of a contract. Names are unique among active gates. */
export interface Gate {
  id: string;
  contractId: string;
  /** e.g. "Main gate". */
  name: string;
  type: GateType;
  createdAt: Date;
  updatedAt: Date;
  deletedAt: Date | null;
}

export function gateSnapshot(gate: Gate): AuditSnapshot {
  return {
    id: gate.id,
    contractId: gate.contractId,
    name: gate.name,
    type: gate.type,
  };
}
