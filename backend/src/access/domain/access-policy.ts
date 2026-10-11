import { matchesSchedule, toLocalTime, type ScheduleRule } from './schedule.js';

export type MembershipRole = 'primary' | 'secondary' | 'employee';
export type ScheduleMode = 'always' | 'scheduled';
export type AccessChannel = 'remote' | 'ble';
export const SERVICES = ['remote_open', 'ble_open'] as const;
export type Service = (typeof SERVICES)[number];

/** Level at which a restriction was defined. Checked from the widest to the narrowest. */
export const RESTRICTION_SCOPES = ['contract', 'unit', 'membership'] as const;
export type RestrictionScope = (typeof RESTRICTION_SCOPES)[number];

export type ScopedSet<T> = Readonly<Record<RestrictionScope, ReadonlySet<T>>>;

/** Deny lists that apply to a membership, grouped by the level they were defined at. */
export interface Restrictions {
  gateIds: ScopedSet<string>;
  services: ScopedSet<Service>;
}

export interface MembershipSnapshot {
  contractId: string;
  role: MembershipRole;
  /** Ignored for primary members. */
  scheduleMode: ScheduleMode;
  scheduleRules: readonly ScheduleRule[];
  suspendedAt: Date | null;
  deletedAt: Date | null;
  validFrom: Date | null;
  validUntil: Date | null;
}

export interface GateSnapshot {
  id: string;
  contractId: string;
}

export interface AccessRequest {
  membership: MembershipSnapshot;
  gate: GateSnapshot;
  channel: AccessChannel;
  restrictions: Restrictions;
  /** IANA time zone of the contract. */
  contractTimeZone: string;
  at: Date;
}

/** Ordered: the first failing check is reported. */
export type DenyReason =
  | 'gate_not_in_contract'
  | 'membership_deleted'
  | 'membership_suspended'
  | 'membership_not_yet_valid'
  | 'membership_expired'
  | 'invalid_channel'
  | 'service_restricted'
  | 'gate_restricted'
  | 'invalid_role'
  | 'invalid_schedule_mode'
  | 'outside_schedule';

export type AccessDecision =
  | { granted: true }
  | { granted: false; reason: DenyReason; scope?: RestrictionScope };

function serviceFor(channel: AccessChannel): Service | undefined {
  switch (channel) {
    case 'remote':
      return 'remote_open';
    case 'ble':
      return 'ble_open';
    default:
      return undefined;
  }
}

const GRANTED: AccessDecision = { granted: true };

const deny = (reason: DenyReason, scope?: RestrictionScope): AccessDecision =>
  scope ? { granted: false, reason, scope } : { granted: false, reason };

/**
 * Returns the widest scope whose deny list contains the value, if any. The most
 * restrictive level wins: lower levels can't re-enable what a higher one restricts.
 */
export function restrictedAt<T>(
  restrictions: ScopedSet<T>,
  value: T,
): RestrictionScope | undefined {
  return RESTRICTION_SCOPES.find((scope) => restrictions[scope].has(value));
}

/**
 * Decides whether a member may open a gate at a given instant through a channel.
 * Restrictions at contract, unit or membership level all deny: the most restrictive wins.
 * Fails closed: any unexpected channel, role or schedule mode denies access.
 * Rules: docs/architecture.md section 3 and ADR-0005.
 */
export function evaluateAccess(request: AccessRequest): AccessDecision {
  const { membership, gate, channel, restrictions, contractTimeZone, at } =
    request;

  if (membership.contractId !== gate.contractId) {
    return deny('gate_not_in_contract');
  }
  if (membership.deletedAt) return deny('membership_deleted');
  if (membership.suspendedAt) return deny('membership_suspended');
  if (membership.validFrom && at < membership.validFrom) {
    return deny('membership_not_yet_valid');
  }
  if (membership.validUntil && at >= membership.validUntil) {
    return deny('membership_expired');
  }

  const service = serviceFor(channel);
  if (!service) return deny('invalid_channel');

  const serviceScope = restrictedAt(restrictions.services, service);
  if (serviceScope) return deny('service_restricted', serviceScope);

  const gateScope = restrictedAt(restrictions.gateIds, gate.id);
  if (gateScope) return deny('gate_restricted', gateScope);

  switch (membership.role) {
    case 'primary':
      return GRANTED;
    case 'secondary':
    case 'employee':
      return evaluateSchedule(membership, contractTimeZone, at);
    default:
      return deny('invalid_role');
  }
}

function evaluateSchedule(
  membership: MembershipSnapshot,
  contractTimeZone: string,
  at: Date,
): AccessDecision {
  switch (membership.scheduleMode) {
    case 'always':
      return GRANTED;
    case 'scheduled':
      return matchesSchedule(
        membership.scheduleRules,
        toLocalTime(at, contractTimeZone),
      )
        ? GRANTED
        : deny('outside_schedule');
    default:
      return deny('invalid_schedule_mode');
  }
}
