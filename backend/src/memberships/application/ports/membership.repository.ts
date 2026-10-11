import type { ScheduleRule } from '../../../access/domain/schedule.js';
import type { AuditActorType } from '../../../shared/application/ports/audit-trail.js';
import type {
  Membership,
  MembershipRole,
  MembershipWithUser,
  ScheduleMode,
} from '../../domain/membership.js';

export interface NewMembership {
  unitId: string;
  userId: string;
  role: MembershipRole;
  scheduleMode: ScheduleMode;
  scheduleRules: ScheduleRule[];
  createdByType: AuditActorType;
  createdById: string;
}

export interface MembershipAccessChanges {
  role: MembershipRole;
  scheduleMode: ScheduleMode;
  /** Replaces all existing rules. */
  scheduleRules: ScheduleRule[];
}

export interface SuspensionActor {
  type: AuditActorType;
  id: string;
}

/**
 * Every method ignores soft-deleted memberships. Writes return the membership with its
 * user, ready for the response.
 */
export abstract class MembershipRepository {
  abstract findActive(
    unitId: string,
    membershipId: string,
  ): Promise<Membership | null>;
  /** Ordered by the user's name. Includes suspended members. */
  abstract listActiveByUnit(unitId: string): Promise<MembershipWithUser[]>;
  /** Members of the role in the unit, suspended ones included: they keep their slot. */
  abstract countActiveByRole(
    unitId: string,
    role: MembershipRole,
  ): Promise<number>;
  /** The user's membership in the unit, if any (at most one active per unit). */
  abstract findActiveForUser(
    unitId: string,
    userId: string,
  ): Promise<Membership | null>;
  abstract existsActiveForUser(
    unitId: string,
    userId: string,
  ): Promise<boolean>;
  /** Throws MemberAlreadyInUnitError if the user already has an active membership in the unit. */
  abstract create(membership: NewMembership): Promise<MembershipWithUser>;
  abstract updateAccess(
    id: string,
    changes: MembershipAccessChanges,
  ): Promise<MembershipWithUser>;
  abstract suspend(
    id: string,
    at: Date,
    by: SuspensionActor,
  ): Promise<MembershipWithUser>;
  abstract reactivate(id: string): Promise<MembershipWithUser>;
  abstract softDelete(id: string, at: Date): Promise<void>;
}
