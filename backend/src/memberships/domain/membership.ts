import type {
  MembershipRole,
  ScheduleMode,
} from '../../access/domain/access-policy.js';
import type { ScheduleRule } from '../../access/domain/schedule.js';
import type { MemberLimits } from '../../contracts/domain/contract.js';
import type {
  AuditActorType,
  AuditSnapshot,
} from '../../shared/application/ports/audit-trail.js';
import { rulesToWindows } from './schedule-window.js';

export const MEMBERSHIP_ROLES = ['primary', 'secondary', 'employee'] as const;
export type { MembershipRole, ScheduleMode };

/** A person who uses the mobile app. One account per phone number. */
export interface AppUser {
  id: string;
  fullName: string;
  /** E.164, e.g. "+584121234567". The app login. */
  phone: string;
  email: string | null;
  createdAt: Date;
}

/** A person in a unit, with a role and (for secondary members and employees) a schedule. */
export interface Membership {
  id: string;
  unitId: string;
  userId: string;
  role: MembershipRole;
  /** Always "always" for primary members. */
  scheduleMode: ScheduleMode;
  /** Empty unless scheduleMode is "scheduled". */
  scheduleRules: ScheduleRule[];
  suspendedAt: Date | null;
  suspendedByType: AuditActorType | null;
  suspendedById: string | null;
  createdByType: AuditActorType;
  createdById: string;
  createdAt: Date;
  deletedAt: Date | null;
}

export interface MembershipWithUser extends Membership {
  user: AppUser;
}

/** The contract's maximum for a role (docs/architecture.md, section 3.2). */
export function memberLimitFor(
  role: MembershipRole,
  limits: MemberLimits,
): number {
  switch (role) {
    case 'primary':
      return limits.maxPrimaryPerUnit;
    case 'secondary':
      return limits.maxSecondaryPerUnit;
    case 'employee':
      return limits.maxEmployeePerUnit;
  }
}

export function membershipSnapshot(membership: Membership): AuditSnapshot {
  return {
    id: membership.id,
    unitId: membership.unitId,
    userId: membership.userId,
    role: membership.role,
    scheduleMode: membership.scheduleMode,
    schedule: rulesToWindows(membership.scheduleRules)
      .map((w) => `${w.dayOfWeek} ${w.start}-${w.end}`)
      .join(', '),
    suspended: membership.suspendedAt !== null,
  };
}
