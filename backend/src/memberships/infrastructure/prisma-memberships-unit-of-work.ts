import { Injectable } from '@nestjs/common';
import { PrismaContractRepository } from '../../contracts/infrastructure/prisma-contract.repository.js';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import { PrismaUnitRepository } from '../../units/infrastructure/prisma-unit.repository.js';
import {
  MembershipsUnitOfWork,
  UnitLock,
  type MembershipsTransaction,
} from '../application/ports/memberships-unit-of-work.js';
import { PrismaAppUserRepository } from './prisma-app-user.repository.js';
import { PrismaMembershipRepository } from './prisma-membership.repository.js';

/**
 * Row lock on the unit (SELECT … FOR UPDATE) until the transaction ends: other requests
 * changing the same unit's members wait, so counting and inserting can't interleave.
 */
class PrismaUnitLock extends UnitLock {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async lock(unitId: string): Promise<void> {
    await this.db
      .$queryRaw`SELECT id FROM "unit" WHERE id = ${unitId}::uuid FOR UPDATE`;
  }
}

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaMembershipsUnitOfWork extends MembershipsUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: MembershipsTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        contracts: new PrismaContractRepository(db),
        units: new PrismaUnitRepository(db),
        unitLock: new PrismaUnitLock(db),
        users: new PrismaAppUserRepository(db),
        memberships: new PrismaMembershipRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
