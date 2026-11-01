import type {
  AccessDirection,
  RemoteFailureReason,
} from '../../access-events/domain/access-event.js';
import {
  CONTROLLER_FAILURE_REASONS,
  type ControllerFailureReason,
} from '../../access-events/domain/controller-event.js';
import type { OpeningReply } from './opening-reply.js';

/** No controller of the gate could be reached over the internet: nothing was sent. */
export const CONTROLLER_OFFLINE: RemoteFailureReason = 'controller_offline';
/**
 * The command was sent and no reply came in time. Also how every attempt is stored while it
 * waits, so a crash halfway still leaves it in the log (ADR-0015).
 */
export const CONTROLLER_TIMEOUT: RemoteFailureReason = 'controller_timeout';

/** How a remote opening is recorded and answered (`denied` comes from the access rules). */
export interface OpeningOutcome {
  result: 'granted' | 'denied' | 'failed';
  reason: string | null;
}

/** The backend's side of what the controller answered, or that it didn't. */
export function outcomeOf(reply: OpeningReply | 'timeout'): OpeningOutcome {
  if (reply === 'timeout') {
    return { result: 'failed', reason: CONTROLLER_TIMEOUT };
  }
  return reply.result === 'granted'
    ? { result: 'granted', reason: null }
    : { result: 'failed', reason: reply.reason };
}

/** What the controller receives on `bluty/{id}/cmd/open` (docs/architecture.md §6). */
export interface OpenCommand {
  eventId: string;
  gateId: string;
  direction: AccessDirection;
  /**
   * Epoch milliseconds: the controller ignores the command after it, so a message the broker
   * delivers late never opens the gate once nobody waits for it.
   */
  expiresAt: number;
}

export function openCommandFor(
  opening: Omit<OpenCommand, 'expiresAt'>,
  now: Date,
  timeoutMs: number,
): OpenCommand {
  return { ...opening, expiresAt: now.getTime() + timeoutMs };
}

/** A controller's answer to a cmd/open, as it reports it on `bluty/{id}/events/access`. */
export interface RemoteReport {
  eventId: string;
  gateId: string;
  reply:
    | { result: 'granted' }
    | { result: 'failed'; reason: ControllerFailureReason };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * The report, or null when the payload isn't one: it comes from a device, never trust it.
 * Only `"channel": "remote"` payloads; BLE reports have no channel.
 */
export function parseRemoteReport(payload: unknown): RemoteReport | null {
  if (typeof payload !== 'object' || payload === null) return null;
  const p = payload as Record<string, unknown>;
  const { eventId, channel, gateId, result } = p;
  const reason = p.reason ?? null;

  if (channel !== 'remote') return null;
  if (!isUuid(eventId) || !isUuid(gateId)) return null;
  // As in BLE reports: the controller only knows whether the gate opened.
  if (result === 'granted') {
    return reason === null ? { eventId, gateId, reply: { result } } : null;
  }
  if (
    result === 'failed' &&
    (CONTROLLER_FAILURE_REASONS as readonly unknown[]).includes(reason)
  ) {
    return {
      eventId,
      gateId,
      reply: { result, reason: reason as ControllerFailureReason },
    };
  }
  return null;
}

function isUuid(value: unknown): value is string {
  return typeof value === 'string' && UUID.test(value);
}
