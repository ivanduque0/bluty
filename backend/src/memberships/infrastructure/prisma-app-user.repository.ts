import type { User as AppUserRow } from '../../generated/prisma/client.js';
import { isUniqueViolation } from '../../shared/infrastructure/prisma-errors.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  AppUserRepository,
  type NewAppUser,
} from '../application/ports/app-user.repository.js';
import { AppUserEmailTakenError } from '../domain/membership-errors.js';
import type { AppUser } from '../domain/membership.js';
import { normalizeText } from '../../shared/domain/normalize-text.js';

export class PrismaAppUserRepository extends AppUserRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findByPhone(phone: string): Promise<AppUser | null> {
    const row = await this.db.user.findUnique({ where: { phone } });
    return row ? toAppUser(row) : null;
  }

  async existsByEmail(email: string): Promise<boolean> {
    return (await this.db.user.count({ where: { email } })) > 0;
  }

  async create(user: NewAppUser): Promise<AppUser> {
    // Phone and email are unique. The unit is locked by the caller, so a phone race can
    // only come from another unit; the email check above covers the common case.
    try {
      return toAppUser(
        await this.db.user.create({
          data: { ...user, fullNameNormalized: normalizeText(user.fullName) },
        }),
      );
    } catch (error) {
      if (isUniqueViolation(error)) throw new AppUserEmailTakenError();
      throw error;
    }
  }
}

export function toAppUser(row: AppUserRow): AppUser {
  return {
    id: row.id,
    fullName: row.fullName,
    phone: row.phone,
    email: row.email,
    createdAt: row.createdAt,
  };
}
