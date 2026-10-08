import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

/** Maximum members of each role per unit (docs/architecture.md, section 3.2). */
export interface MemberLimits {
  maxPrimaryPerUnit: number;
  maxSecondaryPerUnit: number;
  maxEmployeePerUnit: number;
}

export const DEFAULT_MEMBER_LIMITS: Readonly<MemberLimits> = {
  maxPrimaryPerUnit: 2,
  maxSecondaryPerUnit: 2,
  maxEmployeePerUnit: 2,
};

export const MAX_MEMBER_LIMIT = 100;

/** A customer site, e.g. a residential building. */
export interface Contract extends MemberLimits {
  id: string;
  name: string;
  address: string | null;
  /** IANA time zone used to evaluate schedules, e.g. "America/Bogota". */
  timezone: string;
  createdAt: Date;
  updatedAt: Date;
  deletedAt: Date | null;
}

/** True for time zones the runtime knows (IANA names such as "Europe/Dublin" or "UTC"). */
export function isValidTimeZone(timeZone: string): boolean {
  try {
    new Intl.DateTimeFormat('en-US', { timeZone });
    return true;
  } catch {
    return false;
  }
}

export function contractSnapshot(contract: Contract): AuditSnapshot {
  return {
    id: contract.id,
    name: contract.name,
    address: contract.address,
    timezone: contract.timezone,
    maxPrimaryPerUnit: contract.maxPrimaryPerUnit,
    maxSecondaryPerUnit: contract.maxSecondaryPerUnit,
    maxEmployeePerUnit: contract.maxEmployeePerUnit,
  };
}
