import type { User as AppUserRow } from '../../generated/prisma/client.js';
import type { AppUser } from '../../memberships/domain/membership.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  AppAccountRepository,
  type AppMembershipView,
} from '../application/ports/app-account.repository.js';

/** Reads app users and memberships (owned by memberships) with only what the app needs. */
export class PrismaAppAccountRepository extends AppAccountRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findByPhone(phone: string): Promise<AppUser | null> {
    const row = await this.db.user.findUnique({ where: { phone } });
    return row ? toAppUser(row) : null;
  }

  async findById(id: string): Promise<AppUser | null> {
    const row = await this.db.user.findUnique({ where: { id } });
    return row ? toAppUser(row) : null;
  }

  async listMemberships(userId: string): Promise<AppMembershipView[]> {
    const rows = await this.db.membership.findMany({
      where: {
        userId,
        deletedAt: null,
        unit: { deletedAt: null, contract: { deletedAt: null } },
      },
      include: { unit: { include: { contract: true } } },
      orderBy: [
        { unit: { contract: { name: 'asc' } } },
        { unit: { label: 'asc' } },
      ],
    });
    return rows.map((row) => ({
      id: row.id,
      role: row.role,
      suspended: row.suspendedAt !== null,
      unit: { id: row.unit.id, label: row.unit.label },
      contract: {
        id: row.unit.contract.id,
        name: row.unit.contract.name,
        timezone: row.unit.contract.timezone,
      },
    }));
  }
}

function toAppUser(row: AppUserRow): AppUser {
  return {
    id: row.id,
    fullName: row.fullName,
    phone: row.phone,
    email: row.email,
    createdAt: row.createdAt,
  };
}
