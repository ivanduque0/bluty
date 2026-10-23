import type { Actuator as ActuatorRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  ActuatorRepository,
  type ActuatorChanges,
} from '../application/ports/actuator.repository.js';
import type { Actuator } from '../domain/actuator.js';

/** IP uniqueness: see the note on PrismaControllerDeviceRepository. */
export class PrismaActuatorRepository extends ActuatorRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findById(contractId: string, id: string): Promise<Actuator | null> {
    const row = await this.db.actuator.findFirst({
      where: { id, contractId },
    });
    return row ? toActuator(row) : null;
  }

  async listByContract(contractId: string): Promise<Actuator[]> {
    const rows = await this.db.actuator.findMany({
      where: { contractId },
      orderBy: { ipAddress: 'asc' },
    });
    return rows.map(toActuator);
  }

  async listByNetwork(networkId: string): Promise<Actuator[]> {
    const rows = await this.db.actuator.findMany({ where: { networkId } });
    return rows.map(toActuator);
  }

  async existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean> {
    const count = await this.db.actuator.count({
      where: {
        contractId,
        ipAddress,
        ...(exceptId && { id: { not: exceptId } }),
      },
    });
    return count > 0;
  }

  async create(actuator: {
    contractId: string;
    gateId: string;
    ipAddress: string;
    networkId: string | null;
  }): Promise<Actuator> {
    return toActuator(await this.db.actuator.create({ data: actuator }));
  }

  async update(id: string, changes: ActuatorChanges): Promise<Actuator> {
    return toActuator(
      await this.db.actuator.update({ where: { id }, data: changes }),
    );
  }

  async delete(id: string): Promise<void> {
    // Links go with it: ON DELETE CASCADE on controller_actuator.
    await this.db.actuator.delete({ where: { id } });
  }
}

function toActuator(row: ActuatorRow): Actuator {
  return {
    id: row.id,
    contractId: row.contractId,
    gateId: row.gateId,
    ipAddress: row.ipAddress,
    networkId: row.networkId,
    firmwareVersion: row.firmwareVersion,
    createdAt: row.createdAt,
  };
}
