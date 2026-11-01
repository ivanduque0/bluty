import type { AccessChannel } from '../../../access/domain/access-policy.js';
import type {
  AccessDirection,
  AccessEvent,
  AccessResult,
  EventSnapshot,
  ReportedEvent,
} from '../../domain/access-event.js';
import type { ControllerEvent } from '../../domain/controller-event.js';
import type { EventCursor } from '../../domain/event-cursor.js';

/** A BLE attempt from the app, validated, with the device identifier taken from the server. */
export interface NewAppEvent extends ReportedEvent {
  deviceIdentifier: string;
}

/** A controller's report, validated, with the names filled from the backend's data. */
export interface NewControllerEvent extends ControllerEvent {
  snapshot: EventSnapshot;
}

/** What the backend knows about a controller's report, to validate it and name it. */
export interface ControllerEventContext {
  /** Null unless the gate has an actuator linked to this controller. */
  gate: { contractId: string; name: string } | null;
  /** Null when there's no such membership (deleted ones included: events arrive late). */
  membership: {
    contractId: string;
    userFullName: string;
    userPhone: string;
    unitLabel: string;
    contractName: string;
  } | null;
}

/**
 * The app's report always wins over the controller's (ADR-0003):
 * - stored: first report of this event.
 * - duplicate: already known. From the app: its snapshot texts were applied, the direction
 *   filled in if missing, and its result and reason too if only the controller had reported;
 *   the rest kept. From the controller: only marked as reported by the device.
 * - conflict: the id exists for another member or gate; nothing was changed.
 */
export type IngestOutcome =
  | { status: 'stored' }
  | { status: 'duplicate'; storedOccurredAt: Date }
  | { status: 'conflict' };

/**
 * A remote opening as the backend records it (ADR-0015): the app asked for it, the names
 * are the backend's, and occurredAt is the server's time of the request.
 */
export interface NewRemoteAttempt {
  id: string;
  gateId: string;
  membershipId: string;
  direction: AccessDirection;
  occurredAt: Date;
  deviceIdentifier: string;
  result: AccessResult;
  reason: string | null;
  snapshot: EventSnapshot;
}

/** Who an existing event belongs to, and what's stored for it. */
export interface StoredEventSummary {
  gateId: string;
  membershipId: string;
  channel: AccessChannel;
  result: AccessResult;
  reason: string | null;
  occurredAt: Date;
}

/** The controller's answer to a remote opening (its report on `events/access`). */
export interface RemoteReportUpdate {
  eventId: string;
  gateId: string;
  result: 'granted' | 'failed';
}

export interface EventFilters {
  gateId?: string;
  unitId?: string;
  membershipId?: string;
  result?: AccessResult;
  direction?: AccessDirection;
  /** Inclusive. */
  from?: Date;
  /** Exclusive. */
  to?: Date;
  /** Name or phone of the person, as typed in the CMS (see personSearch). */
  search?: string;
}

export interface PageRequest {
  cursor: EventCursor | null;
  limit: number;
}

export interface EventPage {
  /** Newest first. */
  items: AccessEvent[];
  /** Null on the last page. */
  nextCursor: EventCursor | null;
}

export abstract class AccessEventRepository {
  /** The user's memberships among these ids, deleted ones included (events can arrive late). */
  abstract findMembershipsOfUser(
    userId: string,
    membershipIds: string[],
  ): Promise<{ id: string; contractId: string }[]>;
  /** Gates among these ids, deleted ones included. */
  abstract findGates(
    gateIds: string[],
  ): Promise<{ id: string; contractId: string }[]>;
  /** Insert-or-merge in a single statement, so concurrent reports can't duplicate an event. */
  abstract ingestFromApp(event: NewAppEvent): Promise<IngestOutcome>;
  abstract findControllerEventContext(
    controllerId: string,
    gateId: string,
    membershipId: string,
  ): Promise<ControllerEventContext>;
  /** Insert-or-merge in a single statement, like ingestFromApp. */
  abstract ingestFromController(
    event: NewControllerEvent,
  ): Promise<IngestOutcome>;
  /** Whether the gate has an actuator linked to this controller. */
  abstract isGateDrivenBy(
    controllerId: string,
    gateId: string,
  ): Promise<boolean>;
  abstract findEvent(eventId: string): Promise<StoredEventSummary | null>;
  /**
   * Inserts a remote opening (channel `remote`); false when the id already exists, which is
   * left untouched.
   */
  abstract recordRemoteAttempt(attempt: NewRemoteAttempt): Promise<boolean>;
  /**
   * The outcome of a remote opening the backend waited for. Only replaces the provisional
   * `failed · controller_timeout`, so it never undoes a `granted` the controller's report
   * already set.
   */
  abstract completeRemoteAttempt(
    eventId: string,
    outcome: { result: 'granted' | 'failed'; reason: string | null },
  ): Promise<void>;
  /**
   * The controller's report of a remote opening of this gate: always marks it as reported by
   * the device; a stored `failed · controller_timeout` becomes `granted` when the report is
   * `granted` (a late reply, ADR-0015); nothing else changes. False when there's no remote
   * event with this id on this gate.
   */
  abstract applyRemoteReport(report: RemoteReportUpdate): Promise<boolean>;
  abstract listForContract(
    contractId: string,
    filters: EventFilters,
    page: PageRequest,
  ): Promise<EventPage>;
  abstract listForUser(userId: string, page: PageRequest): Promise<EventPage>;
}
