import type { CmsUser as CmsUserRow } from '../../generated/prisma/client.js';
import { isUniqueViolation } from '../../shared/infrastructure/prisma-errors.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  CmsUserRepository,
  type NewCmsUser,
} from '../application/ports/cms-user.repository.js';
import { CmsEmailTakenError } from '../domain/cms-user-errors.js';
import type { CmsUser } from '../domain/cms-user.js';

export class PrismaCmsUserRepository extends CmsUserRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActiveById(id: string): Promise<CmsUser | null> {
    const row = await this.db.cmsUser.findFirst({
      where: { id, deletedAt: null },
    });
    return row ? toDomain(row) : null;
  }

  async existsByEmail(email: string): Promise<boolean> {
    return (await this.db.cmsUser.count({ where: { email } })) > 0;
  }

  async listActive(): Promise<CmsUser[]> {
    const rows = await this.db.cmsUser.findMany({
      where: { deletedAt: null },
      orderBy: { createdAt: 'asc' },
    });
    return rows.map(toDomain);
  }

  async create(user: NewCmsUser): Promise<CmsUser> {
    try {
      return toDomain(await this.db.cmsUser.create({ data: user }));
    } catch (error) {
      // Unique index on email: covers the race between existsByEmail and create.
      if (isUniqueViolation(error)) throw new CmsEmailTakenError();
      throw error;
    }
  }

  async softDelete(id: string, at: Date): Promise<void> {
    await this.db.cmsUser.update({ where: { id }, data: { deletedAt: at } });
  }

  async updatePasswordHash(id: string, passwordHash: string): Promise<void> {
    await this.db.cmsUser.update({ where: { id }, data: { passwordHash } });
  }
}

function toDomain(row: CmsUserRow): CmsUser {
  return {
    id: row.id,
    email: row.email,
    fullName: row.fullName,
    role: row.role,
    passwordHash: row.passwordHash,
    createdAt: row.createdAt,
    deletedAt: row.deletedAt,
  };
}
