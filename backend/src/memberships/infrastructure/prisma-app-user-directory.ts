import type { Prisma } from '../../generated/prisma/client.js';
import { normalizeText } from '../../shared/domain/normalize-text.js';
import { personSearch } from '../../shared/domain/person-search.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  AppUserDirectory,
  type AppUserFilters,
  type AppUserMembershipPage,
} from '../application/ports/app-user-directory.js';
import type { AppUserCursor } from '../domain/app-user-cursor.js';

export class PrismaAppUserDirectory extends AppUserDirectory {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async search(
    { search, contractId }: AppUserFilters,
    { cursor, limit }: { cursor: AppUserCursor | null; limit: number },
  ): Promise<AppUserMembershipPage> {
    const rows = await this.db.membership.findMany({
      where: {
        AND: [
          // Only memberships that still give access: not removed, in a live unit and contract.
          {
            deletedAt: null,
            unit: {
              deletedAt: null,
              contract: { deletedAt: null },
              ...(contractId && { contractId }),
            },
          },
          search ? { user: matches(search) } : {},
          after(cursor),
        ],
      },
      // By person; a person's memberships stay together, in a stable order.
      orderBy: [{ user: { fullNameNormalized: 'asc' } }, { id: 'asc' }],
      take: limit + 1,
      include: {
        user: {
          select: {
            fullName: true,
            fullNameNormalized: true,
            phone: true,
            email: true,
          },
        },
        unit: {
          select: {
            label: true,
            contractId: true,
            contract: { select: { name: true } },
          },
        },
      },
    });

    const page = rows.slice(0, limit);
    const last = page.at(-1);
    return {
      items: page.map((row) => ({
        membershipId: row.id,
        role: row.role,
        suspended: row.suspendedAt !== null,
        unitId: row.unitId,
        unitLabel: row.unit.label,
        contractId: row.unit.contractId,
        contractName: row.unit.contract.name,
        userId: row.userId,
        fullName: row.user.fullName,
        phone: row.user.phone,
        email: row.user.email,
      })),
      nextCursor:
        rows.length > limit && last
          ? { name: last.user.fullNameNormalized, id: last.id }
          : null,
    };
  }
}

/** Name without accents or case, or phone digits; both columns are trigram-indexed. */
function matches(search: string): Prisma.UserWhereInput {
  const { name, phoneDigits } = personSearch(search);
  return {
    OR: [
      { fullNameNormalized: { contains: normalizeText(name) } },
      ...(phoneDigits ? [{ phone: { contains: phoneDigits } }] : []),
    ],
  };
}

/** Keyset: after (person's normalized name, membership id) of the last row shown. */
function after(cursor: AppUserCursor | null): Prisma.MembershipWhereInput {
  if (!cursor) return {};
  return {
    OR: [
      { user: { fullNameNormalized: { gt: cursor.name } } },
      { user: { fullNameNormalized: cursor.name }, id: { gt: cursor.id } },
    ],
  };
}
