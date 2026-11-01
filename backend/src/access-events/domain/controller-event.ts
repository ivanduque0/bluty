import { ACCESS_DIRECTIONS, type AccessDirection } from './access-event.js';

/**
 * Why an opening the controller accepted didn't happen: it couldn't reach the gate's
 * actuator, or the actuator refused its command (ADR-0014).
 */
export const CONTROLLER_FAILURE_REASONS = [
  'actuator_unreachable',
  'actuator_rejected',
] as const;
export type ControllerFailureReason =
  (typeof CONTROLLER_FAILURE_REASONS)[number];

/**
 * A BLE opening as the controller reports it on `bluty/{id}/events/access`: the fields it got
 * in the app's signed command (ADR-0011) and what happened at the gate. The app's report of
 * the same event always wins over it (ADR-0003): this one is the backup for when the app
 * never reports.
 */
export interface ControllerEvent {
  id: string;
  gateId: string;
  membershipId: string;
  deviceIdentifier: string;
  direction: AccessDirection;
  /** The phone's clock, which the app sent in the command. */
  occurredAt: Date;
  result: 'granted' | 'failed';
  reason: ControllerFailureReason | null;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
/** ANDROID_ID is 16 characters, the iOS Keychain UUID 36 (ADR-0007): room for both. */
const MAX_DEVICE_IDENTIFIER_LENGTH = 64;

/** The event, or null when the payload isn't one: it comes from a device, never trust it. */
export function parseControllerEvent(payload: unknown): ControllerEvent | null {
  if (typeof payload !== 'object' || payload === null) return null;
  const p = payload as Record<string, unknown>;
  const { eventId, gateId, membershipId, deviceIdentifier, direction } = p;
  const { occurredAt, result } = p;
  const reason = p.reason ?? null;

  if (!isUuid(eventId) || !isUuid(gateId) || !isUuid(membershipId)) {
    return null;
  }
  if (!isDeviceIdentifier(deviceIdentifier)) return null;
  if (!(ACCESS_DIRECTIONS as readonly unknown[]).includes(direction)) {
    return null;
  }
  // Integer milliseconds a Date can hold (up to 8.64e15): bigger ones make an Invalid Date.
  if (
    !Number.isSafeInteger(occurredAt) ||
    (occurredAt as number) < 0 ||
    Number.isNaN(new Date(occurredAt as number).getTime())
  ) {
    return null;
  }
  // The controller only knows whether the gate opened: denials are the app's.
  if (result === 'granted') {
    if (reason !== null) return null;
  } else if (result === 'failed') {
    if (!(CONTROLLER_FAILURE_REASONS as readonly unknown[]).includes(reason)) {
      return null;
    }
  } else {
    return null;
  }

  return {
    id: eventId,
    gateId,
    membershipId,
    deviceIdentifier,
    direction: direction as AccessDirection,
    occurredAt: new Date(occurredAt as number),
    result,
    reason: reason as ControllerFailureReason | null,
  };
}

/**
 * A controller's answer to a remote opening (`"channel": "remote"`), which shares the topic
 * with BLE reports but is handled by remote opening (ADR-0015). BLE reports have no channel.
 */
export function isRemoteReport(payload: unknown): boolean {
  return (
    typeof payload === 'object' &&
    payload !== null &&
    (payload as Record<string, unknown>).channel === 'remote'
  );
}

function isUuid(value: unknown): value is string {
  return typeof value === 'string' && UUID.test(value);
}

function isDeviceIdentifier(value: unknown): value is string {
  return (
    typeof value === 'string' &&
    value.length > 0 &&
    value.length <= MAX_DEVICE_IDENTIFIER_LENGTH &&
    /^[\x20-\x7e]+$/.test(value)
  );
}
