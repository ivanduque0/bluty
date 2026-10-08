import type { CmsUser as CmsUserRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  CmsAccountRepository,
  type CmsAccount,
} from '../application/ports/cms-account.repository.js';

/** Reads the cms_user table (owned by cms-users) with only what authentication needs. */
export class PrismaCmsAccountRepository extends CmsAccountRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActiveByEmail(email: string): Promise<CmsAccount | null> {
    return toAccount(
      await this.db.cmsUser.findFirst({ where: { email, deletedAt: null } }),
    );
  }

  async findActiveById(id: string): Promise<CmsAccount | null> {
    return toAccount(
      await this.db.cmsUser.findFirst({ where: { id, deletedAt: null } }),
    );
  }
}

function toAccount(row: CmsUserRow | null): CmsAccount | null {
  if (!row) return null;
  return {
    id: row.id,
    email: row.email,
    fullName: row.fullName,
    role: row.role,
    passwordHash: row.passwordHash,
    createdAt: row.createdAt,
  };
}
