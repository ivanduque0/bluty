import { InMemoryUserDeviceRepository } from '../../../app-auth/application/testing/in-memory-app-auth.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import type { AccessEvent, EventSnapshot } from '../../domain/access-event.js';
import {
  AccessEventRepository,
  type ControllerEventContext,
  type EventFilters,
  type EventPage,
  type IngestOutcome,
  type NewAppEvent,
  type NewControllerEvent,
  type PageRequest,
} from '../ports/access-event.repository.js';
import { ReportAppEventsUseCase } from '../use-cases/report-app-events.use-case.js';
import { ReportControllerEventUseCase } from '../use-cases/report-controller-event.use-case.js';
import { personSearch } from '../../../shared/domain/person-search.js';
import { normalizeText } from '../../../shared/domain/normalize-text.js';

/** In-memory adapters for unit-testing access event use cases without a database. */

export class InMemoryAccessEventRepository extends AccessEventRepository {
  readonly rows = new Map<string, AccessEvent & { userId: string }>();
  /** membershipId → owner and contract. */
  readonly memberships = new Map<
    string,
    { userId: string; contractId: string }
  >();
  /** gateId → contract. */
  readonly gates = new Map<string, string>();
  /** gateId → name. */
  readonly gateNames = new Map<string, string>();
  /** controllerId → the gates it drives (through its linked actuators). */
  readonly controllerGates = new Map<string, Set<string>>();
  /** membershipId → the names the backend has for it. */
  readonly membershipNames = new Map<string, Omit<EventSnapshot, 'gateName'>>();

  constructor(private readonly clock: FixedClock) {
    super();
  }

  findMembershipsOfUser(
    userId: string,
    ids: string[],
  ): Promise<{ id: string; contractId: string }[]> {
    return Promise.resolve(
      ids
        .filter((id) => this.memberships.get(id)?.userId === userId)
        .map((id) => ({
          id,
          contractId: this.memberships.get(id)!.contractId,
        })),
    );
  }

  findGates(ids: string[]): Promise<{ id: string; contractId: string }[]> {
    return Promise.resolve(
      ids
        .filter((id) => this.gates.has(id))
        .map((id) => ({ id, contractId: this.gates.get(id)! })),
    );
  }

  /** Same merge rules as the SQL statement (ADR-0003). */
  ingestFromApp(event: NewAppEvent): Promise<IngestOutcome> {
    const existing = this.rows.get(event.id);
    if (!existing) {
      this.rows.set(event.id, {
        id: event.id,
        gateId: event.gateId,
        membershipId: event.membershipId,
        channel: 'ble',
        direction: event.direction,
        result: event.result,
        reason: event.reason,
        occurredAt: event.occurredAt,
        receivedAt: this.clock.now(),
        reportedByApp: true,
        reportedByDevice: false,
        snapshotFromApp: true,
        snapshot: event.snapshot,
        userId: this.memberships.get(event.membershipId)!.userId,
      });
      return Promise.resolve({ status: 'stored' });
    }
    if (
      existing.membershipId !== event.membershipId ||
      existing.gateId !== event.gateId
    ) {
      return Promise.resolve({ status: 'conflict' });
    }
    this.rows.set(event.id, {
      ...existing,
      reportedByApp: true,
      snapshotFromApp: true,
      direction: existing.direction ?? event.direction,
      // The app wins over the controller; between two app reports the first one stays.
      ...(!existing.reportedByApp && {
        result: event.result,
        reason: event.reason,
      }),
      snapshot: event.snapshot,
    });
    return Promise.resolve({
      status: 'duplicate',
      storedOccurredAt: existing.occurredAt,
    });
  }

  findControllerEventContext(
    controllerId: string,
    gateId: string,
    membershipId: string,
  ): Promise<ControllerEventContext> {
    const drives = this.controllerGates.get(controllerId)?.has(gateId);
    const membership = this.memberships.get(membershipId);
    return Promise.resolve({
      gate: drives
        ? {
            contractId: this.gates.get(gateId)!,
            name: this.gateNames.get(gateId)!,
          }
        : null,
      membership: membership
        ? {
            contractId: membership.contractId,
            ...this.membershipNames.get(membershipId)!,
          }
        : null,
    });
  }

  /** Same merge rules as the SQL statement (ADR-0003). */
  ingestFromController(event: NewControllerEvent): Promise<IngestOutcome> {
    const existing = this.rows.get(event.id);
    if (!existing) {
      this.rows.set(event.id, {
        id: event.id,
        gateId: event.gateId,
        membershipId: event.membershipId,
        channel: 'ble',
        direction: event.direction,
        result: event.result,
        reason: event.reason,
        occurredAt: event.occurredAt,
        receivedAt: this.clock.now(),
        reportedByApp: false,
        reportedByDevice: true,
        snapshotFromApp: false,
        snapshot: event.snapshot,
        userId: this.memberships.get(event.membershipId)!.userId,
      });
      return Promise.resolve({ status: 'stored' });
    }
    if (
      existing.membershipId !== event.membershipId ||
      existing.gateId !== event.gateId
    ) {
      return Promise.resolve({ status: 'conflict' });
    }
    this.rows.set(event.id, { ...existing, reportedByDevice: true });
    return Promise.resolve({
      status: 'duplicate',
      storedOccurredAt: existing.occurredAt,
    });
  }

  listForContract(
    contractId: string,
    filters: EventFilters,
    page: PageRequest,
  ): Promise<EventPage> {
    return this.page(
      (e) =>
        this.gates.get(e.gateId) === contractId &&
        (!filters.gateId || e.gateId === filters.gateId) &&
        (!filters.result || e.result === filters.result) &&
        (!filters.direction || e.direction === filters.direction) &&
        (!filters.search || matchesSearch(e, filters.search)),
      page,
    );
  }

  listForUser(userId: string, page: PageRequest): Promise<EventPage> {
    return this.page((e) => e.userId === userId, page);
  }

  private page(
    matches: (event: AccessEvent & { userId: string }) => boolean,
    { cursor, limit }: PageRequest,
  ): Promise<EventPage> {
    const sorted = [...this.rows.values()]
      .filter(matches)
      .sort(
        (a, b) =>
          b.occurredAt.getTime() - a.occurredAt.getTime() ||
          b.id.localeCompare(a.id),
      )
      .filter(
        (e) =>
          !cursor ||
          e.occurredAt < cursor.occurredAt ||
          (e.occurredAt.getTime() === cursor.occurredAt.getTime() &&
            e.id < cursor.id),
      )
      .map(({ userId: _userId, ...event }) => event);
    const items = sorted.slice(0, limit);
    const last = items.at(-1);
    return Promise.resolve({
      items,
      nextCursor:
        sorted.length > limit && last
          ? { occurredAt: last.occurredAt, id: last.id }
          : null,
    });
  }
}

export function createAccessEventsTestKit() {
  const clock = new FixedClock(new Date('2026-10-11T12:00:00Z'));
  const events = new InMemoryAccessEventRepository(clock);
  const devices = new InMemoryUserDeviceRepository(clock);
  const report = new ReportAppEventsUseCase(events, devices, clock);
  const reportFromController = new ReportControllerEventUseCase(events, clock);
  return { clock, events, devices, report, reportFromController };
}

/** Same matching as the Prisma repository: name without accents contains, or phone digits contain. */
function matchesSearch(event: AccessEvent, search: string): boolean {
  const { name, phoneDigits } = personSearch(search);
  return (
    normalizeText(event.snapshot.userFullName).includes(normalizeText(name)) ||
    (!!phoneDigits && event.snapshot.userPhone.includes(phoneDigits))
  );
}
