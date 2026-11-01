import type { Controller as ControllerRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  ControllerDeviceRepository,
  type ControllerChanges,
  type NewControllerDevice,
} from '../application/ports/controller-device.repository.js';
import type { ControllerDevice } from '../domain/controller-device.js';

/**
 * The unique indexes back the name and IP checks, but use cases run those checks under the
 * contract lock, so a unique violation here would be a bug and is left to surface as a 500.
 */
export class PrismaControllerDeviceRepository extends ControllerDeviceRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findById(
    contractId: string,
    id: string,
  ): Promise<ControllerDevice | null> {
    const row = await this.db.controller.findFirst({
      where: { id, contractId },
    });
    return row ? toController(row) : null;
  }

  async listByContract(contractId: string): Promise<ControllerDevice[]> {
    const rows = await this.db.controller.findMany({
      where: { contractId },
      orderBy: { name: 'asc' },
    });
    return rows.map(toController);
  }

  async listByNetwork(networkId: string): Promise<ControllerDevice[]> {
    const rows = await this.db.controller.findMany({ where: { networkId } });
    return rows.map(toController);
  }

  async existsName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean> {
    const count = await this.db.controller.count({
      where: { contractId, name, ...(exceptId && { id: { not: exceptId } }) },
    });
    return count > 0;
  }

  async existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean> {
    const count = await this.db.controller.count({
      where: {
        contractId,
        ipAddress,
        ...(exceptId && { id: { not: exceptId } }),
      },
    });
    return count > 0;
  }

  async create(controller: NewControllerDevice): Promise<ControllerDevice> {
    return toController(await this.db.controller.create({ data: controller }));
  }

  async update(
    id: string,
    changes: ControllerChanges,
  ): Promise<ControllerDevice> {
    return toController(
      await this.db.controller.update({ where: { id }, data: changes }),
    );
  }

  async replaceSecret(id: string, secretEncrypted: string): Promise<void> {
    await this.db.controller.update({
      where: { id },
      data: { secretEncrypted },
    });
  }

  async findSecretEncrypted(id: string): Promise<string | null> {
    const row = await this.db.controller.findUnique({
      where: { id },
      select: { secretEncrypted: true },
    });
    return row?.secretEncrypted ?? null;
  }

  async delete(id: string): Promise<void> {
    // Links go with it: ON DELETE CASCADE on controller_actuator.
    await this.db.controller.delete({ where: { id } });
  }
}

function toController(row: ControllerRow): ControllerDevice {
  return {
    id: row.id,
    contractId: row.contractId,
    name: row.name,
    description: row.description,
    ipAddress: row.ipAddress,
    networkId: row.networkId,
    bleName: row.bleName,
    connectivity: row.connectivity,
    thingName: row.thingName,
    firmwareVersion: row.firmwareVersion,
    status: row.status,
    lastSeenAt: row.lastSeenAt,
    rssi: row.rssi,
    createdAt: row.createdAt,
  };
}
