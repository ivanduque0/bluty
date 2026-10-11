import type {
  RestrictionScope,
  Restrictions,
  ScopedSet,
} from '../../access/domain/access-policy.js';
import type { Prisma } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  RestrictionRepository,
  type GateRestrictionWithName,
  type RestrictionAuthor,
} from '../application/ports/restriction.repository.js';
import type {
  GateRestriction,
  RestrictionTarget,
  Service,
  ServiceRestriction,
} from '../domain/restriction.js';

/** Scope columns: exactly one is set per row (CHECK constraint in the migration). */
interface ScopeColumns {
  contractId: string | null;
  unitId: string | null;
  membershipId: string | null;
}

function scopeWhere(target: RestrictionTarget) {
  switch (target.scope) {
    case 'contract':
      return { contractId: target.contractId };
    case 'unit':
      return { unitId: target.unitId };
    case 'membership':
      return { membershipId: target.membershipId };
  }
}

function toTarget(row: ScopeColumns): RestrictionTarget {
  if (row.contractId) return { scope: 'contract', contractId: row.contractId };
  if (row.unitId) return { scope: 'unit', unitId: row.unitId };
  return { scope: 'membership', membershipId: row.membershipId! };
}

function scopeOf(row: ScopeColumns): RestrictionScope {
  return toTarget(row).scope;
}

export class PrismaRestrictionRepository extends RestrictionRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async listGateRestrictions(
    target: RestrictionTarget,
  ): Promise<GateRestrictionWithName[]> {
    const rows = await this.db.gateRestriction.findMany({
      where: { ...scopeWhere(target), gate: { deletedAt: null } },
      include: { gate: { select: { name: true } } },
      orderBy: { gate: { name: 'asc' } },
    });
    return rows.map((row) => ({
      ...toGateRestriction(row),
      gateName: row.gate.name,
    }));
  }

  async listServiceRestrictions(
    target: RestrictionTarget,
  ): Promise<ServiceRestriction[]> {
    const rows = await this.db.serviceRestriction.findMany({
      where: scopeWhere(target),
      orderBy: { service: 'asc' },
    });
    return rows.map(toServiceRestriction);
  }

  async findGateRestriction(
    target: RestrictionTarget,
    gateId: string,
  ): Promise<GateRestriction | null> {
    const row = await this.db.gateRestriction.findFirst({
      where: { ...scopeWhere(target), gateId },
    });
    return row ? toGateRestriction(row) : null;
  }

  async findServiceRestriction(
    target: RestrictionTarget,
    service: Service,
  ): Promise<ServiceRestriction | null> {
    const row = await this.db.serviceRestriction.findFirst({
      where: { ...scopeWhere(target), service },
    });
    return row ? toServiceRestriction(row) : null;
  }

  /**
   * INSERT … ON CONFLICT DO NOTHING, then read the row: idempotent even when two requests
   * race. (Catching the unique violation instead would leave the PostgreSQL transaction
   * aborted, so the follow-up read would fail.)
   */
  async addGateRestriction(
    target: RestrictionTarget,
    gateId: string,
    by: RestrictionAuthor,
  ): Promise<GateRestriction> {
    await this.db.gateRestriction.createMany({
      data: [
        {
          ...scopeWhere(target),
          gateId,
          createdByType: by.type,
          createdById: by.id,
        },
      ],
      skipDuplicates: true,
    });
    return (await this.findGateRestriction(target, gateId))!;
  }

  /** Same idempotent insert as addGateRestriction. */
  async addServiceRestriction(
    target: RestrictionTarget,
    service: Service,
    by: RestrictionAuthor,
  ): Promise<ServiceRestriction> {
    await this.db.serviceRestriction.createMany({
      data: [
        {
          ...scopeWhere(target),
          service,
          createdByType: by.type,
          createdById: by.id,
        },
      ],
      skipDuplicates: true,
    });
    return (await this.findServiceRestriction(target, service))!;
  }

  async removeGateRestriction(id: string): Promise<void> {
    await this.db.gateRestriction.delete({ where: { id } });
  }

  async removeServiceRestriction(id: string): Promise<void> {
    await this.db.serviceRestriction.delete({ where: { id } });
  }

  async applicableTo(member: {
    contractId: string;
    unitId: string;
    membershipId: string;
  }): Promise<Restrictions> {
    const anyLevel = {
      OR: [
        { contractId: member.contractId },
        { unitId: member.unitId },
        { membershipId: member.membershipId },
      ],
    };
    const [gateRows, serviceRows] = await Promise.all([
      this.db.gateRestriction.findMany({ where: anyLevel }),
      this.db.serviceRestriction.findMany({ where: anyLevel }),
    ]);

    return {
      gateIds: groupByScope(gateRows, (row) => row.gateId),
      services: groupByScope(serviceRows, (row) => row.service),
    };
  }
}

function groupByScope<Row extends ScopeColumns, T>(
  rows: Row[],
  valueOf: (row: Row) => T,
): ScopedSet<T> {
  const sets = {
    contract: new Set<T>(),
    unit: new Set<T>(),
    membership: new Set<T>(),
  };
  for (const row of rows) sets[scopeOf(row)].add(valueOf(row));
  return sets;
}

function toGateRestriction(
  row: Prisma.GateRestrictionGetPayload<object>,
): GateRestriction {
  return {
    id: row.id,
    target: toTarget(row),
    gateId: row.gateId,
    createdByType: row.createdByType,
    createdById: row.createdById,
    createdAt: row.createdAt,
  };
}

function toServiceRestriction(
  row: Prisma.ServiceRestrictionGetPayload<object>,
): ServiceRestriction {
  return {
    id: row.id,
    target: toTarget(row),
    service: row.service,
    createdByType: row.createdByType,
    createdById: row.createdById,
    createdAt: row.createdAt,
  };
}
