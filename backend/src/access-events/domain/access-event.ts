import type {
  AccessChannel,
  DenyReason,
} from '../../access/domain/access-policy.js';

export const ACCESS_RESULTS = ['granted', 'denied', 'failed'] as const;
export type AccessResult = (typeof ACCESS_RESULTS)[number];

/** Whether the person was entering or leaving, as they chose in the app. */
export const ACCESS_DIRECTIONS = ['entry', 'exit'] as const;
export type AccessDirection = (typeof ACCESS_DIRECTIONS)[number];

/**
 * Why the app refused a BLE open: the checks it runs on synced data, plus what only the
 * app can find: an expired sync, a time zone it can't read, a gate or membership missing
 * from its data.
 */
export const APP_DENY_REASONS = [
  'membership_suspended',
  'service_restricted',
  'gate_restricted',
  'invalid_role',
  'invalid_schedule_mode',
  'outside_schedule',
  'sync_expired',
  'unknown_time_zone',
  'not_in_synced_data',
] as const satisfies readonly (
  DenyReason | 'sync_expired' | 'unknown_time_zone' | 'not_in_synced_data'
)[];
export type AppDenyReason = (typeof APP_DENY_REASONS)[number];

/**
 * Why an allowed BLE open didn't happen. `missing_key` and `invalid_key`: the phone has
 * no usable key for the controller, so nothing was sent. `actuator_*`: the controller
 * accepted it but the gate's actuator didn't open, as it tells the app (ADR-0011).
 */
export const APP_FAILURE_REASONS = [
  'ble_connection_failed',
  'controller_rejected',
  'timeout',
  'missing_key',
  'invalid_key',
  'actuator_unreachable',
  'actuator_rejected',
] as const;
export type AppFailureReason = (typeof APP_FAILURE_REASONS)[number];

/**
 * Why an allowed remote open didn't happen, as the backend records it (ADR-0015): no
 * controller of the gate was online, or the one it sent the command to didn't answer in time.
 * Failures the controller reports carry its own reasons instead (ControllerFailureReason).
 */
export const REMOTE_FAILURE_REASONS = [
  'controller_offline',
  'controller_timeout',
] as const;
export type RemoteFailureReason = (typeof REMOTE_FAILURE_REASONS)[number];

export const APP_EVENT_REASONS = [
  ...APP_DENY_REASONS,
  ...APP_FAILURE_REASONS,
] as const;
export type AppEventReason = AppDenyReason | AppFailureReason;

/**
 * Names as the user saw them in the app when the event happened. Kept with the event so
 * the log stays readable after renames or deletions (ADR-0003).
 */
export interface EventSnapshot {
  userFullName: string;
  userPhone: string;
  unitLabel: string;
  contractName: string;
  gateName: string;
}

export interface AccessEvent {
  /** Generated at the origin (the app), never by the database (ADR-0003). */
  id: string;
  gateId: string;
  membershipId: string;
  channel: AccessChannel;
  /** Null only for events recorded before the app sent it. */
  direction: AccessDirection | null;
  result: AccessResult;
  reason: string | null;
  /** Phone clock at the moment of the attempt. */
  occurredAt: Date;
  receivedAt: Date;
  reportedByApp: boolean;
  reportedByDevice: boolean;
  snapshotFromApp: boolean;
  snapshot: EventSnapshot;
}

/** An attempt reported by the app, before validation. */
export interface ReportedEvent {
  id: string;
  gateId: string;
  membershipId: string;
  direction: AccessDirection;
  result: AccessResult;
  reason: AppEventReason | null;
  occurredAt: Date;
  snapshot: EventSnapshot;
}

export const REJECTION_REASONS = [
  'membership_not_found',
  'gate_not_in_contract',
  'invalid_reason',
  'occurred_in_future',
  'too_old',
  'event_id_conflict',
] as const;
export type RejectionReason = (typeof REJECTION_REASONS)[number];

/** Allowed clock skew for phones that run a bit fast. */
const FUTURE_TOLERANCE_MS = 5 * 60 * 1000;
/** A phone can be offline for days, but months-old events aren't accepted. */
export const MAX_EVENT_AGE_DAYS = 30;
const DAY_MS = 24 * 60 * 60 * 1000;

/** Checks that need no database: the reason fits the result and the time is plausible. */
export function checkReportedEvent(
  event: Pick<ReportedEvent, 'result' | 'reason' | 'occurredAt'>,
  now: Date,
): RejectionReason | null {
  if (!reasonFits(event.result, event.reason)) return 'invalid_reason';
  return checkOccurredAt(event.occurredAt, now);
}

/** The phone's time is plausible: not in the future beyond some skew, nor too old. */
export function checkOccurredAt(
  occurredAt: Date,
  now: Date,
): 'occurred_in_future' | 'too_old' | null {
  const age = now.getTime() - occurredAt.getTime();
  if (age < -FUTURE_TOLERANCE_MS) return 'occurred_in_future';
  if (age > MAX_EVENT_AGE_DAYS * DAY_MS) return 'too_old';
  return null;
}

function reasonFits(result: AccessResult, reason: string | null): boolean {
  switch (result) {
    case 'granted':
      return reason === null;
    case 'denied':
      return (APP_DENY_REASONS as readonly string[]).includes(reason ?? '');
    case 'failed':
      return (APP_FAILURE_REASONS as readonly string[]).includes(reason ?? '');
    default:
      return false;
  }
}
