import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  SyncReadModel,
  type SyncController,
  type SyncGate,
  type SyncMembership,
} from '../application/ports/sync-read-model.js';

/** One query per list, whatever the number of memberships, gates or controllers. */
export class PrismaSyncReadModel extends SyncReadModel {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async listMemberships(userId: string): Promise<SyncMembership[]> {
    const rows = await this.db.membership.findMany({
      where: {
        userId,
        deletedAt: null,
        unit: { deletedAt: null, contract: { deletedAt: null } },
      },
      include: {
        scheduleRules: true,
        unit: { include: { contract: true } },
      },
      orderBy: [
        { unit: { contract: { name: 'asc' } } },
        { unit: { label: 'asc' } },
      ],
    });
    return rows.map((row) => ({
      id: row.id,
      role: row.role,
      suspended: row.suspendedAt !== null,
      scheduleMode: row.scheduleMode,
      scheduleRules: row.scheduleRules.map((rule) => ({
        dayOfWeek: rule.dayOfWeek,
        startMinute: rule.startMinute,
        endMinute: rule.endMinute,
      })),
      unit: { id: row.unit.id, label: row.unit.label },
      contract: {
        id: row.unit.contract.id,
        name: row.unit.contract.name,
        timezone: row.unit.contract.timezone,
        maxPrimaryPerUnit: row.unit.contract.maxPrimaryPerUnit,
        maxSecondaryPerUnit: row.unit.contract.maxSecondaryPerUnit,
        maxEmployeePerUnit: row.unit.contract.maxEmployeePerUnit,
      },
    }));
  }

  async listGates(contractIds: string[]): Promise<SyncGate[]> {
    if (contractIds.length === 0) return [];
    return this.db.gate.findMany({
      where: { contractId: { in: contractIds }, deletedAt: null },
      select: { id: true, contractId: true, name: true, type: true },
      orderBy: { name: 'asc' },
    });
  }

  async listControllers(contractIds: string[]): Promise<SyncController[]> {
    if (contractIds.length === 0) return [];
    const rows = await this.db.controller.findMany({
      where: { contractId: { in: contractIds } },
      select: {
        id: true,
        contractId: true,
        name: true,
        bleName: true,
        secretEncrypted: true,
        actuators: { select: { actuator: { select: { gateId: true } } } },
      },
      orderBy: { name: 'asc' },
    });
    return rows.map(({ actuators, ...controller }) => ({
      ...controller,
      gateIds: actuators.map((link) => link.actuator.gateId),
    }));
  }
}
