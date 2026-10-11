import type { Prisma } from '../../generated/prisma/client.js';
import { isUniqueViolation } from '../../shared/infrastructure/prisma-errors.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  MembershipRepository,
  type MembershipAccessChanges,
  type NewMembership,
  type SuspensionActor,
} from '../application/ports/membership.repository.js';
import { MemberAlreadyInUnitError } from '../domain/membership-errors.js';
import type {
  Membership,
  MembershipRole,
  MembershipWithUser,
} from '../domain/membership.js';
import { toAppUser } from './prisma-app-user.repository.js';

const WITH_RULES = { scheduleRules: true } satisfies Prisma.MembershipInclude;
const WITH_RULES_AND_USER = {
  scheduleRules: true,
  user: true,
} satisfies Prisma.MembershipInclude;

type MembershipRow = Prisma.MembershipGetPayload<{
  include: typeof WITH_RULES;
}>;
type MembershipWithUserRow = Prisma.MembershipGetPayload<{
  include: typeof WITH_RULES_AND_USER;
}>;

export class PrismaMembershipRepository extends MembershipRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActive(
    unitId: string,
    membershipId: string,
  ): Promise<Membership | null> {
    const row = await this.db.membership.findFirst({
      where: { id: membershipId, unitId, deletedAt: null },
      include: WITH_RULES,
    });
    return row ? toDomain(row) : null;
  }

  async findActiveForUser(
    unitId: string,
    userId: string,
  ): Promise<Membership | null> {
    const row = await this.db.membership.findFirst({
      where: { unitId, userId, deletedAt: null },
      include: WITH_RULES,
    });
    return row ? toDomain(row) : null;
  }

  async listActiveByUnit(unitId: string): Promise<MembershipWithUser[]> {
    const rows = await this.db.membership.findMany({
      where: { unitId, deletedAt: null },
      include: WITH_RULES_AND_USER,
      orderBy: { user: { fullName: 'asc' } },
    });
    return rows.map(toDomainWithUser);
  }

  countActiveByRole(unitId: string, role: MembershipRole): Promise<number> {
    return this.db.membership.count({
      where: { unitId, role, deletedAt: null },
    });
  }

  async existsActiveForUser(unitId: string, userId: string): Promise<boolean> {
    const count = await this.db.membership.count({
      where: { unitId, userId, deletedAt: null },
    });
    return count > 0;
  }

  async create(membership: NewMembership): Promise<MembershipWithUser> {
    const { scheduleRules, ...data } = membership;
    // The partial unique index (unit_id, user_id) WHERE deleted_at IS NULL covers races.
    try {
      const row = await this.db.membership.create({
        data: { ...data, scheduleRules: { create: scheduleRules } },
        include: WITH_RULES_AND_USER,
      });
      return toDomainWithUser(row);
    } catch (error) {
      if (isUniqueViolation(error)) throw new MemberAlreadyInUnitError();
      throw error;
    }
  }

  async updateAccess(
    id: string,
    changes: MembershipAccessChanges,
  ): Promise<MembershipWithUser> {
    const row = await this.db.membership.update({
      where: { id },
      data: {
        role: changes.role,
        scheduleMode: changes.scheduleMode,
        scheduleRules: { deleteMany: {}, create: changes.scheduleRules },
      },
      include: WITH_RULES_AND_USER,
    });
    return toDomainWithUser(row);
  }

  async suspend(
    id: string,
    at: Date,
    by: SuspensionActor,
  ): Promise<MembershipWithUser> {
    const row = await this.db.membership.update({
      where: { id },
      data: { suspendedAt: at, suspendedByType: by.type, suspendedById: by.id },
      include: WITH_RULES_AND_USER,
    });
    return toDomainWithUser(row);
  }

  async reactivate(id: string): Promise<MembershipWithUser> {
    const row = await this.db.membership.update({
      where: { id },
      data: { suspendedAt: null, suspendedByType: null, suspendedById: null },
      include: WITH_RULES_AND_USER,
    });
    return toDomainWithUser(row);
  }

  async softDelete(id: string, at: Date): Promise<void> {
    await this.db.membership.update({
      where: { id },
      data: { deletedAt: at },
    });
  }
}

function toDomainWithUser(row: MembershipWithUserRow): MembershipWithUser {
  return { ...toDomain(row), user: toAppUser(row.user) };
}

function toDomain(row: MembershipRow): Membership {
  return {
    id: row.id,
    unitId: row.unitId,
    userId: row.userId,
    role: row.role,
    scheduleMode: row.scheduleMode,
    scheduleRules: row.scheduleRules.map((rule) => ({
      dayOfWeek: rule.dayOfWeek,
      startMinute: rule.startMinute,
      endMinute: rule.endMinute,
    })),
    suspendedAt: row.suspendedAt,
    suspendedByType: row.suspendedByType,
    suspendedById: row.suspendedById,
    createdByType: row.createdByType,
    createdById: row.createdById,
    createdAt: row.createdAt,
    deletedAt: row.deletedAt,
  };
}
