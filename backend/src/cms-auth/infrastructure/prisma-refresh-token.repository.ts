import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  RefreshTokenRepository,
  type NewRefreshToken,
} from '../application/ports/refresh-token.repository.js';
import type { RefreshToken } from '../domain/refresh-token.js';

export class PrismaRefreshTokenRepository extends RefreshTokenRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findById(id: string): Promise<RefreshToken | null> {
    const row = await this.db.cmsRefreshToken.findUnique({ where: { id } });
    if (!row) return null;
    return {
      id: row.id,
      cmsUserId: row.cmsUserId,
      tokenHash: row.tokenHash,
      expiresAt: row.expiresAt,
      revokedAt: row.revokedAt,
      replacedById: row.replacedById,
    };
  }

  async create(token: NewRefreshToken): Promise<void> {
    await this.db.cmsRefreshToken.create({ data: token });
  }

  async revokeIfActive(
    id: string,
    at: Date,
    replacedById?: string,
  ): Promise<boolean> {
    // Conditional update: atomic in the database, so concurrent rotations can't both succeed.
    const { count } = await this.db.cmsRefreshToken.updateMany({
      where: { id, revokedAt: null },
      data: { revokedAt: at, replacedById },
    });
    return count === 1;
  }

  async revokeAllForUser(cmsUserId: string, at: Date): Promise<void> {
    await this.db.cmsRefreshToken.updateMany({
      where: { cmsUserId, revokedAt: null },
      data: { revokedAt: at },
    });
  }
}
