import { Prisma } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  AccessEventRepository,
  type ControllerEventContext,
  type EventFilters,
  type EventPage,
  type IngestOutcome,
  type NewAppEvent,
  type NewControllerEvent,
  type NewRemoteAttempt,
  type PageRequest,
  type RemoteReportUpdate,
  type StoredEventSummary,
} from '../application/ports/access-event.repository.js';
import type {
  AccessEvent,
  RemoteFailureReason,
} from '../domain/access-event.js';
import { personSearch } from '../../shared/domain/person-search.js';
import { normalizeText } from '../../shared/domain/normalize-text.js';

type AccessEventRow = Prisma.AccessEventGetPayload<object>;

/** How a remote opening is stored while the backend waits for the controller (ADR-0015). */
const PROVISIONAL_REASON: RemoteFailureReason = 'controller_timeout';

/** Gates with an actuator linked to the controller: the ones it may report on. */
const drivenBy = (controllerId: string): Prisma.GateWhereInput => ({
  actuator: { is: { controllers: { some: { controllerId } } } },
});

export class PrismaAccessEventRepository extends AccessEventRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findMembershipsOfUser(
    userId: string,
    membershipIds: string[],
  ): Promise<{ id: string; contractId: string }[]> {
    const rows = await this.db.membership.findMany({
      where: { userId, id: { in: membershipIds } },
      select: { id: true, unit: { select: { contractId: true } } },
    });
    return rows.map((row) => ({ id: row.id, contractId: row.unit.contractId }));
  }

  async findGates(
    gateIds: string[],
  ): Promise<{ id: string; contractId: string }[]> {
    return this.db.gate.findMany({
      where: { id: { in: gateIds } },
      select: { id: true, contractId: true },
    });
  }

  /**
   * ADR-0003 merge rules in one statement: the app always wins over the controller. On an
   * existing id for the same member and gate, the snapshot texts are replaced (the app's
   * names win), reported_by_app is set and the direction is filled in if missing. Result and
   * reason are the app's if only the controller had reported; between two app reports the
   * first one stays. occurred_at keeps its stored value. On an id that belongs to another
   * member or gate, or to a remote opening (ADR-0015: the backend owns those), the WHERE
   * skips the update and nothing is returned.
   */
  async ingestFromApp(event: NewAppEvent): Promise<IngestOutcome> {
    const { snapshot } = event;
    const rows = await this.db.$queryRaw<
      { inserted: boolean; occurredAt: Date }[]
    >`
      INSERT INTO "access_event" (
        "id", "gate_id", "membership_id", "channel", "direction", "result", "reason",
        "occurred_at",
        "reported_by_app", "snapshot_from_app", "device_identifier",
        "user_full_name", "user_full_name_normalized", "user_phone", "unit_label",
        "contract_name", "gate_name"
      ) VALUES (
        ${event.id}::uuid, ${event.gateId}::uuid, ${event.membershipId}::uuid,
        'ble'::"AccessChannel", ${event.direction}::"AccessDirection",
        ${event.result}::"AccessResult", ${event.reason},
        ${event.occurredAt}, true, true, ${event.deviceIdentifier},
        ${snapshot.userFullName}, ${normalizeText(snapshot.userFullName)},
        ${snapshot.userPhone}, ${snapshot.unitLabel}, ${snapshot.contractName},
        ${snapshot.gateName}
      )
      ON CONFLICT ("id") DO UPDATE SET
        "reported_by_app" = true,
        "snapshot_from_app" = true,
        "direction" = COALESCE("access_event"."direction", EXCLUDED."direction"),
        "result" = CASE WHEN "access_event"."reported_by_app"
          THEN "access_event"."result" ELSE EXCLUDED."result" END,
        "reason" = CASE WHEN "access_event"."reported_by_app"
          THEN "access_event"."reason" ELSE EXCLUDED."reason" END,
        "user_full_name" = EXCLUDED."user_full_name",
        "user_full_name_normalized" = EXCLUDED."user_full_name_normalized",
        "user_phone" = EXCLUDED."user_phone",
        "unit_label" = EXCLUDED."unit_label",
        "contract_name" = EXCLUDED."contract_name",
        "gate_name" = EXCLUDED."gate_name"
      WHERE "access_event"."channel" = 'ble'::"AccessChannel"
        AND "access_event"."membership_id" = EXCLUDED."membership_id"
        AND "access_event"."gate_id" = EXCLUDED."gate_id"
      RETURNING (xmax = 0) AS "inserted", "occurred_at" AS "occurredAt"`;

    const [row] = rows;
    if (!row) return { status: 'conflict' };
    return row.inserted
      ? { status: 'stored' }
      : { status: 'duplicate', storedOccurredAt: row.occurredAt };
  }

  async findControllerEventContext(
    controllerId: string,
    gateId: string,
    membershipId: string,
  ): Promise<ControllerEventContext> {
    const [gate, membership] = await Promise.all([
      this.db.gate.findFirst({
        where: { id: gateId, ...drivenBy(controllerId) },
        select: { contractId: true, name: true },
      }),
      this.db.membership.findUnique({
        where: { id: membershipId },
        select: {
          user: { select: { fullName: true, phone: true } },
          unit: {
            select: {
              label: true,
              contractId: true,
              contract: { select: { name: true } },
            },
          },
        },
      }),
    ]);
    return {
      gate,
      membership: membership && {
        contractId: membership.unit.contractId,
        userFullName: membership.user.fullName,
        userPhone: membership.user.phone,
        unitLabel: membership.unit.label,
        contractName: membership.unit.contract.name,
      },
    };
  }

  /**
   * ADR-0003: a controller's report never changes what's stored, the app's always wins. A
   * new id is inserted with the backend's names (snapshot_from_app = false); an existing one
   * for the same member and gate only gets reported_by_device. On an id of another member
   * or gate, or of a remote opening, nothing is returned.
   */
  async ingestFromController(
    event: NewControllerEvent,
  ): Promise<IngestOutcome> {
    const { snapshot } = event;
    const rows = await this.db.$queryRaw<
      { inserted: boolean; occurredAt: Date }[]
    >`
      INSERT INTO "access_event" (
        "id", "gate_id", "membership_id", "channel", "direction", "result", "reason",
        "occurred_at",
        "reported_by_device", "snapshot_from_app", "device_identifier",
        "user_full_name", "user_full_name_normalized", "user_phone", "unit_label",
        "contract_name", "gate_name"
      ) VALUES (
        ${event.id}::uuid, ${event.gateId}::uuid, ${event.membershipId}::uuid,
        'ble'::"AccessChannel", ${event.direction}::"AccessDirection",
        ${event.result}::"AccessResult", ${event.reason},
        ${event.occurredAt}, true, false, ${event.deviceIdentifier},
        ${snapshot.userFullName}, ${normalizeText(snapshot.userFullName)},
        ${snapshot.userPhone}, ${snapshot.unitLabel}, ${snapshot.contractName},
        ${snapshot.gateName}
      )
      ON CONFLICT ("id") DO UPDATE SET "reported_by_device" = true
      WHERE "access_event"."channel" = 'ble'::"AccessChannel"
        AND "access_event"."membership_id" = EXCLUDED."membership_id"
        AND "access_event"."gate_id" = EXCLUDED."gate_id"
      RETURNING (xmax = 0) AS "inserted", "occurred_at" AS "occurredAt"`;

    const [row] = rows;
    if (!row) return { status: 'conflict' };
    return row.inserted
      ? { status: 'stored' }
      : { status: 'duplicate', storedOccurredAt: row.occurredAt };
  }

  async isGateDrivenBy(controllerId: string, gateId: string): Promise<boolean> {
    const gate = await this.db.gate.findFirst({
      where: { id: gateId, ...drivenBy(controllerId) },
      select: { id: true },
    });
    return gate !== null;
  }

  async findEvent(eventId: string): Promise<StoredEventSummary | null> {
    return this.db.accessEvent.findUnique({
      where: { id: eventId },
      select: {
        gateId: true,
        membershipId: true,
        channel: true,
        result: true,
        reason: true,
        occurredAt: true,
      },
    });
  }

  /** DO NOTHING on an existing id: a concurrent retry may have recorded it first. */
  async recordRemoteAttempt(attempt: NewRemoteAttempt): Promise<boolean> {
    const { snapshot } = attempt;
    const inserted = await this.db.$executeRaw`
      INSERT INTO "access_event" (
        "id", "gate_id", "membership_id", "channel", "direction", "result", "reason",
        "occurred_at",
        "reported_by_app", "snapshot_from_app", "device_identifier",
        "user_full_name", "user_full_name_normalized", "user_phone", "unit_label",
        "contract_name", "gate_name"
      ) VALUES (
        ${attempt.id}::uuid, ${attempt.gateId}::uuid, ${attempt.membershipId}::uuid,
        'remote'::"AccessChannel", ${attempt.direction}::"AccessDirection",
        ${attempt.result}::"AccessResult", ${attempt.reason},
        ${attempt.occurredAt}, true, false, ${attempt.deviceIdentifier},
        ${snapshot.userFullName}, ${normalizeText(snapshot.userFullName)},
        ${snapshot.userPhone}, ${snapshot.unitLabel}, ${snapshot.contractName},
        ${snapshot.gateName}
      )
      ON CONFLICT ("id") DO NOTHING`;
    return inserted === 1;
  }

  async completeRemoteAttempt(
    eventId: string,
    outcome: { result: 'granted' | 'failed'; reason: string | null },
  ): Promise<void> {
    await this.db.accessEvent.updateMany({
      where: {
        id: eventId,
        channel: 'remote',
        result: 'failed',
        reason: PROVISIONAL_REASON,
      },
      data: outcome,
    });
  }

  /**
   * ADR-0015 in one statement. SET expressions read the row as it was, so both CASEs test
   * the stored timeout before either changes it.
   */
  async applyRemoteReport(report: RemoteReportUpdate): Promise<boolean> {
    const lateGrant = Prisma.sql`${report.result === 'granted'}::boolean
      AND "result" = 'failed' AND "reason" = ${PROVISIONAL_REASON}`;
    const updated = await this.db.$executeRaw`
      UPDATE "access_event" SET
        "reported_by_device" = true,
        "result" = CASE WHEN ${lateGrant} THEN 'granted'::"AccessResult" ELSE "result" END,
        "reason" = CASE WHEN ${lateGrant} THEN NULL ELSE "reason" END
      WHERE "id" = ${report.eventId}::uuid
        AND "channel" = 'remote'
        AND "gate_id" = ${report.gateId}::uuid`;
    return updated === 1;
  }

  async listForContract(
    contractId: string,
    filters: EventFilters,
    page: PageRequest,
  ): Promise<EventPage> {
    return this.list(
      {
        gate: { contractId },
        gateId: filters.gateId,
        membershipId: filters.membershipId,
        result: filters.result,
        direction: filters.direction,
        ...(filters.unitId && { membership: { unitId: filters.unitId } }),
        occurredAt: { gte: filters.from, lt: filters.to },
        ...(filters.search && searchWhere(filters.search)),
      },
      page,
    );
  }

  async listForUser(userId: string, page: PageRequest): Promise<EventPage> {
    return this.list({ membership: { userId } }, page);
  }

  private async list(
    where: Prisma.AccessEventWhereInput,
    { cursor, limit }: PageRequest,
  ): Promise<EventPage> {
    const rows = await this.db.accessEvent.findMany({
      where: {
        AND: [
          where,
          cursor
            ? {
                OR: [
                  { occurredAt: { lt: cursor.occurredAt } },
                  { occurredAt: cursor.occurredAt, id: { lt: cursor.id } },
                ],
              }
            : {},
        ],
      },
      orderBy: [{ occurredAt: 'desc' }, { id: 'desc' }],
      take: limit + 1,
    });
    const items = rows.slice(0, limit).map(toDomain);
    const last = items.at(-1);
    return {
      items,
      nextCursor:
        rows.length > limit && last
          ? { occurredAt: last.occurredAt, id: last.id }
          : null,
    };
  }
}

/**
 * Name or phone, from the snapshot kept with each event (the names as they were then).
 * Names are compared without accents or case through their normalized column, phones by
 * their digits; both columns have trigram indexes (ADR-0009).
 */
function searchWhere(search: string): Prisma.AccessEventWhereInput {
  const { name, phoneDigits } = personSearch(search);
  return {
    OR: [
      { userFullNameNormalized: { contains: normalizeText(name) } },
      ...(phoneDigits ? [{ userPhone: { contains: phoneDigits } }] : []),
    ],
  };
}

function toDomain(row: AccessEventRow): AccessEvent {
  return {
    id: row.id,
    gateId: row.gateId,
    membershipId: row.membershipId,
    channel: row.channel,
    direction: row.direction,
    result: row.result,
    reason: row.reason,
    occurredAt: row.occurredAt,
    receivedAt: row.receivedAt,
    reportedByApp: row.reportedByApp,
    reportedByDevice: row.reportedByDevice,
    snapshotFromApp: row.snapshotFromApp,
    snapshot: {
      userFullName: row.userFullName,
      userPhone: row.userPhone,
      unitLabel: row.unitLabel,
      contractName: row.contractName,
      gateName: row.gateName,
    },
  };
}
