import type {
  RestrictionScope,
  Service,
} from '../../access/domain/access-policy.js';
import type {
  AuditActorType,
  AuditSnapshot,
} from '../../shared/application/ports/audit-trail.js';

export type { RestrictionScope, Service };
export { SERVICES } from '../../access/domain/access-policy.js';

/** Who a restriction applies to: a whole contract, a unit, or one member. */
export type RestrictionTarget =
  | { scope: 'contract'; contractId: string }
  | { scope: 'unit'; unitId: string }
  | { scope: 'membership'; membershipId: string };

interface RestrictionBase {
  id: string;
  target: RestrictionTarget;
  createdByType: AuditActorType;
  createdById: string;
  createdAt: Date;
}

/** The target can't use this gate. */
export interface GateRestriction extends RestrictionBase {
  gateId: string;
}

/** The target can't use this service (e.g. remote opening). */
export interface ServiceRestriction extends RestrictionBase {
  service: Service;
}

export function targetId(target: RestrictionTarget): string {
  switch (target.scope) {
    case 'contract':
      return target.contractId;
    case 'unit':
      return target.unitId;
    case 'membership':
      return target.membershipId;
  }
}

export function restrictionSnapshot(
  restriction: GateRestriction | ServiceRestriction,
): AuditSnapshot {
  return {
    id: restriction.id,
    scope: restriction.target.scope,
    targetId: targetId(restriction.target),
    ...('gateId' in restriction
      ? { gateId: restriction.gateId }
      : { service: restriction.service }),
  };
}
