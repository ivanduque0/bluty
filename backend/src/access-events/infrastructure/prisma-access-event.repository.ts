import type { Prisma } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  AccessEventRepository,
  type EventFilters,
  type EventPage,
  type IngestOutcome,
  type NewAppEvent,
  type PageRequest,
} from '../application/ports/access-event.repository.js';
import type { AccessEvent } from '../domain/access-event.js';
import { personSearch } from '../../shared/domain/person-search.js';
import { normalizeText } from '../../shared/domain/normalize-text.js';

type AccessEventRow = Prisma.AccessEventGetPayload<object>;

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
   * ADR-0003 merge rules in one statement. On an existing id for the same member and gate,
   * only the snapshot texts are replaced (the app's names win), reported_by_app is set and
   * the direction is filled in if missing (only the app knows it); result, direction and
   * occurred_at keep their stored values. On an id that belongs to another member
   * or gate, the WHERE skips the update and nothing is returned.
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
        "user_full_name" = EXCLUDED."user_full_name",
        "user_full_name_normalized" = EXCLUDED."user_full_name_normalized",
        "user_phone" = EXCLUDED."user_phone",
        "unit_label" = EXCLUDED."unit_label",
        "contract_name" = EXCLUDED."contract_name",
        "gate_name" = EXCLUDED."gate_name"
      WHERE "access_event"."membership_id" = EXCLUDED."membership_id"
        AND "access_event"."gate_id" = EXCLUDED."gate_id"
      RETURNING (xmax = 0) AS "inserted", "occurred_at" AS "occurredAt"`;

    const [row] = rows;
    if (!row) return { status: 'conflict' };
    return row.inserted
      ? { status: 'stored' }
      : { status: 'duplicate', storedOccurredAt: row.occurredAt };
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
