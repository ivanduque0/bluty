import {
  restrictedAt,
  SERVICES,
  type RestrictionScope,
  type Restrictions,
  type Service,
} from '../../access/domain/access-policy.js';
import type { GateType } from '../../gates/domain/gate.js';

export interface GateAccess {
  gateId: string;
  name: string;
  type: GateType;
  allowed: boolean;
  /** Widest level that restricts it, or null if allowed. */
  restrictedAt: RestrictionScope | null;
}

export interface ServiceAccess {
  service: Service;
  allowed: boolean;
  restrictedAt: RestrictionScope | null;
}

export interface EffectiveAccess {
  gates: GateAccess[];
  services: ServiceAccess[];
}

/**
 * What a member can actually use once the contract, unit and member restrictions are
 * combined, and which level blocks each item. Uses the same rule as the access policy
 * (the most restrictive level wins), so the CMS shows exactly what will be enforced.
 * Schedules and suspension are not part of this view.
 */
export function effectiveAccess(
  gates: readonly { id: string; name: string; type: GateType }[],
  restrictions: Restrictions,
): EffectiveAccess {
  return {
    gates: gates.map((gate) => {
      const scope = restrictedAt(restrictions.gateIds, gate.id) ?? null;
      return {
        gateId: gate.id,
        name: gate.name,
        type: gate.type,
        allowed: scope === null,
        restrictedAt: scope,
      };
    }),
    services: SERVICES.map((service) => {
      const scope = restrictedAt(restrictions.services, service) ?? null;
      return { service, allowed: scope === null, restrictedAt: scope };
    }),
  };
}
