import type { ControllerActuator as LinkRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import { DeviceLinkRepository } from '../application/ports/device-link.repository.js';
import type { DeviceLink } from '../domain/device-link.js';

export class PrismaDeviceLinkRepository extends DeviceLinkRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async find(
    controllerId: string,
    actuatorId: string,
  ): Promise<DeviceLink | null> {
    const row = await this.db.controllerActuator.findUnique({
      where: { controllerId_actuatorId: { controllerId, actuatorId } },
    });
    return row ? toLink(row) : null;
  }

  async listForController(controllerId: string): Promise<DeviceLink[]> {
    const rows = await this.db.controllerActuator.findMany({
      where: { controllerId },
      orderBy: { createdAt: 'asc' },
    });
    return rows.map(toLink);
  }

  async listForActuator(actuatorId: string): Promise<DeviceLink[]> {
    const rows = await this.db.controllerActuator.findMany({
      where: { actuatorId },
      orderBy: { createdAt: 'asc' },
    });
    return rows.map(toLink);
  }

  async findKeyEncrypted(
    controllerId: string,
    actuatorId: string,
  ): Promise<string | null> {
    const row = await this.db.controllerActuator.findUnique({
      where: { controllerId_actuatorId: { controllerId, actuatorId } },
      select: { localKeyEncrypted: true },
    });
    return row?.localKeyEncrypted ?? null;
  }

  async create(link: {
    controllerId: string;
    actuatorId: string;
    localKeyEncrypted: string;
  }): Promise<DeviceLink> {
    return toLink(await this.db.controllerActuator.create({ data: link }));
  }

  async replaceKey(
    controllerId: string,
    actuatorId: string,
    localKeyEncrypted: string,
  ): Promise<void> {
    await this.db.controllerActuator.update({
      where: { controllerId_actuatorId: { controllerId, actuatorId } },
      data: { localKeyEncrypted },
    });
  }

  async delete(controllerId: string, actuatorId: string): Promise<void> {
    await this.db.controllerActuator.delete({
      where: { controllerId_actuatorId: { controllerId, actuatorId } },
    });
  }
}

function toLink(row: LinkRow): DeviceLink {
  return {
    controllerId: row.controllerId,
    actuatorId: row.actuatorId,
    createdAt: row.createdAt,
  };
}
