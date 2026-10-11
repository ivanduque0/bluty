import type { UserDevice as UserDeviceRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  UserDeviceRepository,
  type NewUserDevice,
} from '../application/ports/user-device.repository.js';
import type { UserDevice } from '../domain/user-device.js';

export class PrismaUserDeviceRepository extends UserDeviceRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActiveForUser(userId: string): Promise<UserDevice | null> {
    const row = await this.db.userDevice.findFirst({
      where: { userId, releasedAt: null },
    });
    return row ? toDomain(row) : null;
  }

  async findById(id: string): Promise<UserDevice | null> {
    const row = await this.db.userDevice.findUnique({ where: { id } });
    return row ? toDomain(row) : null;
  }

  async listForUser(userId: string): Promise<UserDevice[]> {
    const rows = await this.db.userDevice.findMany({
      where: { userId },
      orderBy: { boundAt: 'desc' },
    });
    return rows.map(toDomain);
  }

  async bind(device: NewUserDevice): Promise<UserDevice> {
    // The partial unique index (user_id) WHERE released_at IS NULL backs the user lock.
    return toDomain(await this.db.userDevice.create({ data: device }));
  }

  async release(id: string, at: Date, releasedById: string): Promise<void> {
    await this.db.userDevice.update({
      where: { id },
      data: { releasedAt: at, releasedById },
    });
  }

  async recordSync(id: string, at: Date): Promise<void> {
    await this.db.userDevice.update({
      where: { id },
      data: { lastSyncAt: at },
    });
  }
}

function toDomain(row: UserDeviceRow): UserDevice {
  return {
    id: row.id,
    userId: row.userId,
    deviceIdentifier: row.deviceIdentifier,
    deviceName: row.deviceName,
    platform: row.platform,
    boundAt: row.boundAt,
    lastSyncAt: row.lastSyncAt,
    releasedAt: row.releasedAt,
    releasedById: row.releasedById,
  };
}
