import type { DeviceNetwork as DeviceNetworkRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  DeviceNetworkRepository,
  type DeviceNetworkChanges,
  type NewDeviceNetwork,
} from '../application/ports/device-network.repository.js';
import type { DeviceNetwork } from '../domain/device-network.js';

/** Name uniqueness: see the note on PrismaControllerDeviceRepository. */
export class PrismaDeviceNetworkRepository extends DeviceNetworkRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findById(
    contractId: string,
    id: string,
  ): Promise<DeviceNetwork | null> {
    const row = await this.db.deviceNetwork.findFirst({
      where: { id, contractId },
    });
    return row ? toNetwork(row) : null;
  }

  async listByContract(contractId: string): Promise<DeviceNetwork[]> {
    const rows = await this.db.deviceNetwork.findMany({
      where: { contractId },
      orderBy: { name: 'asc' },
    });
    return rows.map(toNetwork);
  }

  async existsName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean> {
    const count = await this.db.deviceNetwork.count({
      where: { contractId, name, ...(exceptId && { id: { not: exceptId } }) },
    });
    return count > 0;
  }

  async create(network: NewDeviceNetwork): Promise<DeviceNetwork> {
    return toNetwork(await this.db.deviceNetwork.create({ data: network }));
  }

  async update(
    id: string,
    changes: DeviceNetworkChanges,
  ): Promise<DeviceNetwork> {
    return toNetwork(
      await this.db.deviceNetwork.update({ where: { id }, data: changes }),
    );
  }

  async findPasswordEncrypted(id: string): Promise<string | null> {
    const row = await this.db.deviceNetwork.findUnique({
      where: { id },
      select: { passwordEncrypted: true },
    });
    return row?.passwordEncrypted ?? null;
  }

  async delete(id: string): Promise<void> {
    // The devices' foreign keys are ON DELETE RESTRICT: the use case checks it's empty first.
    await this.db.deviceNetwork.delete({ where: { id } });
  }
}

/** Never includes the password. */
function toNetwork(row: DeviceNetworkRow): DeviceNetwork {
  return {
    id: row.id,
    contractId: row.contractId,
    name: row.name,
    ssid: row.ssid,
    netmask: row.netmask,
    gateway: row.gateway,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  };
}
