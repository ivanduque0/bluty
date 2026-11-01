import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  RemoteOpeningReadModel,
  type OpeningGate,
  type OpeningMembership,
} from '../application/ports/remote-opening-read-model.js';

/** One query each. */
export class PrismaRemoteOpeningReadModel extends RemoteOpeningReadModel {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findMembershipOfUser(
    userId: string,
    membershipId: string,
  ): Promise<OpeningMembership | null> {
    const row = await this.db.membership.findFirst({
      where: { id: membershipId, userId },
      include: {
        scheduleRules: true,
        user: { select: { fullName: true, phone: true } },
        unit: { include: { contract: true } },
      },
    });
    if (!row) return null;
    return {
      id: row.id,
      unitId: row.unitId,
      snapshot: {
        contractId: row.unit.contractId,
        role: row.role,
        scheduleMode: row.scheduleMode,
        scheduleRules: row.scheduleRules.map((rule) => ({
          dayOfWeek: rule.dayOfWeek,
          startMinute: rule.startMinute,
          endMinute: rule.endMinute,
        })),
        suspendedAt: row.suspendedAt,
        // A membership is gone with its unit or contract too.
        deletedAt:
          row.deletedAt ?? row.unit.deletedAt ?? row.unit.contract.deletedAt,
        validFrom: row.validFrom,
        validUntil: row.validUntil,
      },
      contractTimeZone: row.unit.contract.timezone,
      names: {
        userFullName: row.user.fullName,
        userPhone: row.user.phone,
        unitLabel: row.unit.label,
        contractName: row.unit.contract.name,
      },
    };
  }

  async findGate(gateId: string): Promise<OpeningGate | null> {
    return this.db.gate.findFirst({
      where: { id: gateId, deletedAt: null },
      select: { id: true, contractId: true, name: true },
    });
  }

  async findReachableController(gateId: string): Promise<string | null> {
    const controller = await this.db.controller.findFirst({
      where: {
        connectivity: 'online',
        status: 'online',
        actuators: { some: { actuator: { gateId } } },
      },
      orderBy: { lastSeenAt: { sort: 'desc', nulls: 'last' } },
      select: { id: true },
    });
    return controller?.id ?? null;
  }
}
