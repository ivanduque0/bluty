import type { Restrictions } from '../../../access/domain/access-policy.js';
import type { AuditActorType } from '../../../shared/application/ports/audit-trail.js';
import type {
  GateRestriction,
  RestrictionTarget,
  Service,
  ServiceRestriction,
} from '../../domain/restriction.js';

export interface RestrictionAuthor {
  type: AuditActorType;
  id: string;
}

export interface GateRestrictionWithName extends GateRestriction {
  gateName: string;
}

export abstract class RestrictionRepository {
  /** Restrictions defined at exactly this level, gates ordered by name. */
  abstract listGateRestrictions(
    target: RestrictionTarget,
  ): Promise<GateRestrictionWithName[]>;
  abstract listServiceRestrictions(
    target: RestrictionTarget,
  ): Promise<ServiceRestriction[]>;

  abstract findGateRestriction(
    target: RestrictionTarget,
    gateId: string,
  ): Promise<GateRestriction | null>;
  abstract findServiceRestriction(
    target: RestrictionTarget,
    service: Service,
  ): Promise<ServiceRestriction | null>;

  /** Idempotent: returns the existing restriction if another request created it first. */
  abstract addGateRestriction(
    target: RestrictionTarget,
    gateId: string,
    by: RestrictionAuthor,
  ): Promise<GateRestriction>;
  /** Idempotent: returns the existing restriction if another request created it first. */
  abstract addServiceRestriction(
    target: RestrictionTarget,
    service: Service,
    by: RestrictionAuthor,
  ): Promise<ServiceRestriction>;

  abstract removeGateRestriction(id: string): Promise<void>;
  abstract removeServiceRestriction(id: string): Promise<void>;

  /** Every restriction that applies to a member, grouped by the level it was set at. */
  abstract applicableTo(member: {
    contractId: string;
    unitId: string;
    membershipId: string;
  }): Promise<Restrictions>;
}
