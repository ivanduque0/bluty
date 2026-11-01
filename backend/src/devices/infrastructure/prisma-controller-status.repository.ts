import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  ControllerStatusRepository,
  type Heartbeat,
} from '../application/ports/controller-status.repository.js';

/**
 * Single UPDATE statements: a heartbeat and the sweep never overwrite each other, since
 * PostgreSQL re-checks the sweep's condition on a row a heartbeat has just updated.
 */
export class PrismaControllerStatusRepository extends ControllerStatusRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async markOnline(id: string, heartbeat: Heartbeat): Promise<boolean> {
    const { count } = await this.db.controller.updateMany({
      where: { id, connectivity: 'online' },
      data: {
        status: 'online',
        lastSeenAt: heartbeat.seenAt,
        ...(heartbeat.firmwareVersion !== null && {
          firmwareVersion: heartbeat.firmwareVersion,
        }),
        ...(heartbeat.rssi !== null && { rssi: heartbeat.rssi }),
      },
    });
    return count > 0;
  }

  async markOffline(id: string): Promise<boolean> {
    const { count } = await this.db.controller.updateMany({
      where: { id, connectivity: 'online' },
      data: { status: 'offline' },
    });
    return count > 0;
  }

  async markSilentOffline(cutoff: Date): Promise<number> {
    const { count } = await this.db.controller.updateMany({
      where: {
        status: 'online',
        OR: [{ lastSeenAt: { lt: cutoff } }, { lastSeenAt: null }],
      },
      data: { status: 'offline' },
    });
    return count;
  }
}
