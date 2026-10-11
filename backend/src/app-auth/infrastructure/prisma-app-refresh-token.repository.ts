import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  AppRefreshTokenRepository,
  type NewAppRefreshToken,
} from '../application/ports/app-refresh-token.repository.js';
import type { AppRefreshToken } from '../domain/app-refresh-token.js';

export class PrismaAppRefreshTokenRepository extends AppRefreshTokenRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findById(id: string): Promise<AppRefreshToken | null> {
    const row = await this.db.appRefreshToken.findUnique({ where: { id } });
    if (!row) return null;
    return {
      id: row.id,
      userDeviceId: row.userDeviceId,
      tokenHash: row.tokenHash,
      expiresAt: row.expiresAt,
      revokedAt: row.revokedAt,
      replacedById: row.replacedById,
    };
  }

  async create(token: NewAppRefreshToken): Promise<void> {
    await this.db.appRefreshToken.create({ data: token });
  }

  async revokeIfActive(
    id: string,
    at: Date,
    replacedById?: string,
  ): Promise<boolean> {
    // Conditional update: atomic in the database, so concurrent rotations can't both succeed.
    const { count } = await this.db.appRefreshToken.updateMany({
      where: { id, revokedAt: null },
      data: { revokedAt: at, replacedById },
    });
    return count === 1;
  }

  async revokeAllForDevice(userDeviceId: string, at: Date): Promise<void> {
    await this.db.appRefreshToken.updateMany({
      where: { userDeviceId, revokedAt: null },
      data: { revokedAt: at },
    });
  }
}
