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
  abstract listForContract(
    contractId: string,
    filters: EventFilters,
    page: PageRequest,
  ): Promise<EventPage>;
  abstract listForUser(userId: string, page: PageRequest): Promise<EventPage>;
}
